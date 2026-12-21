package br.com.remeder.remeder

import android.app.Activity
import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.LinearLayout
import android.widget.RemoteViews
import android.widget.TextView
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.text.Collator
import java.util.Locale

object TelaInicial {
    const val ARQUIVO = "tela_inicial.json"
    const val PREFS = "tela_inicial"
    const val ATUALIZAR = "br.com.remeder.remeder.ATUALIZAR_SEMAFORO"
    private const val CINZA = 0xFF404943.toInt()
    private const val VERMELHO = 0xFFB3261E.toInt()

    fun atualizar(context: Context) {
        val mgr = AppWidgetManager.getInstance(context)
        for (tipo in listOf(SemaforoWidget::class.java, EstoqueWidget::class.java, EstoqueGeralWidget::class.java)) {
            val ids = mgr.getAppWidgetIds(ComponentName(context, tipo))
            if (ids.isEmpty()) continue
            context.sendBroadcast(
                Intent(context, tipo)
                    .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
                    .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids),
            )
        }
    }

    // Largura e altura em dp no retrato; 0 enquanto o launcher não informou (vale o tamanho padrão).
    fun tamanho(mgr: AppWidgetManager, id: Int): Pair<Int, Int> {
        val o = mgr.getAppWidgetOptions(id)
        return o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) to o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
    }

    fun remedios(context: Context): List<JSONObject> {
        val arquivo = File(context.filesDir, ARQUIVO)
        val lista = try {
            JSONArray(arquivo.readText())
        } catch (e: Exception) {
            JSONArray()
        }
        return List(lista.length()) { lista.getJSONObject(it) }
    }

    fun remedioDoWidget(context: Context, widgetId: Int) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getInt("remedio_$widgetId", -1)

    // A action deixa cada PendingIntent único; data não, porque o Flutter a leria como rota.
    fun abrirApp(context: Context, chave: String, extra: String?): PendingIntent = PendingIntent.getActivity(
        context,
        0,
        Intent(context, MainActivity::class.java)
            .setAction("br.com.remeder.remeder.TELA_INICIAL.$chave")
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            .apply { if (extra != null) putExtra(SemaforoService.EXTRA, extra) },
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    fun escolher(context: Context, widgetId: Int): PendingIntent = PendingIntent.getActivity(
        context,
        0,
        Intent(context, EscolherRemedioActivity::class.java)
            .setAction("br.com.remeder.remeder.ESCOLHER.$widgetId")
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    fun situacao(v: RemoteViews, item: JSONObject, medidor: Pair<Int, Int>?, aviso: Int, texto: Int, chave: String) {
        val alerta = item.optBoolean("alerta")
        if (medidor != null) {
            val (verde, vermelho) = medidor
            val semMedidor = item.isNull("nivel")
            v.setViewVisibility(verde, if (semMedidor || alerta) View.GONE else View.VISIBLE)
            v.setViewVisibility(vermelho, if (semMedidor || !alerta) View.GONE else View.VISIBLE)
            if (!semMedidor) v.setProgressBar(if (alerta) vermelho else verde, 100, item.getInt("nivel"), false)
        }
        v.setViewVisibility(aviso, if (alerta) View.VISIBLE else View.GONE)
        v.setTextViewText(texto, item.getString(chave))
        v.setTextColor(texto, if (alerta) VERMELHO else CINZA)
    }
}

class SemaforoWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != TelaInicial.ATUALIZAR) return super.onReceive(context, intent)
        val mgr = AppWidgetManager.getInstance(context)
        onUpdate(context, mgr, mgr.getAppWidgetIds(ComponentName(context, SemaforoWidget::class.java)))
    }

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, id: Int, opcoes: Bundle) =
        onUpdate(context, mgr, intArrayOf(id))

    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        val linha = try {
            JSONArray(File(context.filesDir, SemaforoService.ARQUIVO).readText())
        } catch (e: Exception) {
            JSONArray()
        }
        val agora = System.currentTimeMillis()
        var atual = -1
        for (i in 0 until linha.length()) {
            if (linha.getJSONObject(i).getLong("desde") <= agora) atual = i
        }
        val s = if (atual < 0) null else linha.getJSONObject(atual)
        val texto = s?.getString("rotulo") ?: "Abra o app"
        val rato = s?.optString("rato").orEmpty().ifEmpty { "verde" }
        val (desenho, circulo, selo) = when (rato) {
            "amarelo" -> Triple(R.drawable.rato_amarelo, R.drawable.semaforo_circulo_amarelo, R.drawable.semaforo_selo_amarelo)
            "vermelho" -> Triple(R.drawable.rato_vermelho, R.drawable.semaforo_circulo_vermelho, R.drawable.semaforo_selo_vermelho)
            else -> Triple(R.drawable.rato_verde, R.drawable.semaforo_circulo_verde, R.drawable.semaforo_selo_verde)
        }
        val payload = if (s == null || s.isNull("payload")) "" else s.getString("payload")
        for (id in ids) {
            val (w, h) = TelaInicial.tamanho(mgr, id)
            val layout = when {
                w == 0 -> R.layout.widget_semaforo
                w < 100 || h < 100 -> R.layout.widget_semaforo_rato
                w >= 180 && h >= 180 -> R.layout.widget_semaforo_grande
                else -> R.layout.widget_semaforo
            }
            val v = RemoteViews(context.packageName, layout).apply {
                setImageViewResource(R.id.rato, desenho)
                setInt(R.id.circulo, "setBackgroundResource", circulo)
                if (layout != R.layout.widget_semaforo_rato) {
                    setInt(R.id.rotulo, "setBackgroundResource", selo)
                    setTextViewText(R.id.rotulo, texto)
                    setTextColor(R.id.rotulo, s?.getLong("frente")?.toInt() ?: Color.WHITE)
                }
                setContentDescription(R.id.raiz, "Remeder: $texto. Toque para abrir.")
                setOnClickPendingIntent(R.id.raiz, TelaInicial.abrirApp(context, "semaforo", payload))
            }
            mgr.updateAppWidget(id, v)
        }
        agendar(context, if (atual + 1 < linha.length()) linha.getJSONObject(atual + 1).getLong("desde") else null)
    }

    override fun onDisabled(context: Context) = agendar(context, null)

    private fun agendar(context: Context, quando: Long?) {
        val alarmes = context.getSystemService(AlarmManager::class.java)
        val acordar = PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, SemaforoWidget::class.java).setAction(TelaInicial.ATUALIZAR),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarmes.cancel(acordar)
        if (quando == null) return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarmes.canScheduleExactAlarms()) {
            alarmes.setExact(AlarmManager.RTC, quando, acordar)
        } else {
            alarmes.set(AlarmManager.RTC, quando, acordar)
        }
    }
}

class EstoqueWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        val itens = TelaInicial.remedios(context)
        for (id in ids) mgr.updateAppWidget(id, pintar(context, id, itens))
    }

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, id: Int, opcoes: Bundle) =
        onUpdate(context, mgr, intArrayOf(id))

    override fun onDeleted(context: Context, ids: IntArray) {
        val prefs = context.getSharedPreferences(TelaInicial.PREFS, Context.MODE_PRIVATE).edit()
        for (id in ids) prefs.remove("remedio_$id")
        prefs.apply()
    }

    companion object {
        fun pintar(context: Context, widgetId: Int, itens: List<JSONObject>): RemoteViews {
            val (w, h) = TelaInicial.tamanho(AppWidgetManager.getInstance(context), widgetId)
            val compacto = w != 0 && (w < 100 || h < 110)
            val v = RemoteViews(context.packageName, if (compacto) R.layout.widget_estoque_compacto else R.layout.widget_estoque)
            val medidor = if (compacto) null else R.id.medidor_verde to R.id.medidor_vermelho
            if (!compacto) v.setOnClickPendingIntent(R.id.trocar, TelaInicial.escolher(context, widgetId))
            val remedioId = TelaInicial.remedioDoWidget(context, widgetId)
            val item = itens.firstOrNull { it.getInt("id") == remedioId }
            if (item == null) {
                v.setTextViewText(R.id.nome, "Escolha o remédio")
                v.setViewVisibility(R.id.quantidade, View.GONE)
                medidor?.let { (verde, vermelho) ->
                    v.setViewVisibility(verde, View.GONE)
                    v.setViewVisibility(vermelho, View.GONE)
                }
                v.setViewVisibility(R.id.aviso, View.GONE)
                v.setTextViewText(R.id.situacao, "Toque para escolher")
                v.setTextColor(R.id.situacao, 0xFF404943.toInt())
                v.setContentDescription(R.id.raiz, "Remeder: toque para escolher o remédio.")
                v.setOnClickPendingIntent(R.id.raiz, TelaInicial.escolher(context, widgetId))
                return v
            }
            val nome = item.getString("nome")
            v.setTextViewText(R.id.nome, nome)
            v.setViewVisibility(R.id.quantidade, View.VISIBLE)
            v.setTextViewText(R.id.numero, item.getString("numero"))
            v.setTextViewText(R.id.unidade, item.getString("unidade"))
            TelaInicial.situacao(v, item, medidor, R.id.aviso, R.id.situacao, if (compacto) "curto" else "situacao")
            v.setContentDescription(
                R.id.raiz,
                "$nome: ${item.getString("numero")} ${item.getString("unidade")}, ${item.getString("situacao")}. Toque para abrir.",
            )
            v.setOnClickPendingIntent(R.id.raiz, TelaInicial.abrirApp(context, "remedio/$widgetId", "remedio|${item.getInt("id")}"))
            return v
        }
    }
}

class EstoqueGeralWidget : AppWidgetProvider() {
    private val linhas = listOf(
        intArrayOf(R.id.linha1, R.id.nome1, R.id.verde1, R.id.vermelho1, R.id.aviso1, R.id.curto1),
        intArrayOf(R.id.linha2, R.id.nome2, R.id.verde2, R.id.vermelho2, R.id.aviso2, R.id.curto2),
        intArrayOf(R.id.linha3, R.id.nome3, R.id.verde3, R.id.vermelho3, R.id.aviso3, R.id.curto3),
        intArrayOf(R.id.linha4, R.id.nome4, R.id.verde4, R.id.vermelho4, R.id.aviso4, R.id.curto4),
        intArrayOf(R.id.linha5, R.id.nome5, R.id.verde5, R.id.vermelho5, R.id.aviso5, R.id.curto5),
        intArrayOf(R.id.linha6, R.id.nome6, R.id.verde6, R.id.vermelho6, R.id.aviso6, R.id.curto6),
    )

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, id: Int, opcoes: Bundle) =
        onUpdate(context, mgr, intArrayOf(id))

    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        val itens = TelaInicial.remedios(context)
        for (id in ids) {
            val (w, h) = TelaInicial.tamanho(mgr, id)
            val (cabecalho, cabem) = cabe(if (h == 0) 168 else h)
            val medidor = w == 0 || w >= 200
            val v = RemoteViews(context.packageName, R.layout.widget_estoque_geral)
            v.setViewVisibility(R.id.cabecalho, if (cabecalho) View.VISIBLE else View.GONE)
            v.setTextViewText(R.id.total, if (itens.size == 1) "1 remédio" else "${itens.size} remédios")
            v.setViewVisibility(R.id.vazio, if (itens.isEmpty()) View.VISIBLE else View.GONE)
            for ((i, l) in linhas.withIndex()) {
                val item = itens.getOrNull(i)?.takeIf { i < cabem }
                v.setViewVisibility(l[0], if (item == null) View.GONE else View.VISIBLE)
                if (item == null) continue
                v.setTextViewText(l[1], item.getString("nome"))
                if (!medidor) {
                    v.setViewVisibility(l[2], View.GONE)
                    v.setViewVisibility(l[3], View.GONE)
                }
                TelaInicial.situacao(v, item, if (medidor) l[2] to l[3] else null, l[4], l[5], "curto")
            }
            v.setContentDescription(
                R.id.raiz,
                "Estoque: " + itens.take(cabem).joinToString("; ") { "${it.getString("nome")}, ${it.getString("situacao")}" } +
                    ". Toque para abrir.",
            )
            v.setOnClickPendingIntent(R.id.raiz, TelaInicial.abrirApp(context, "geral", null))
            mgr.updateAppWidget(id, v)
        }
    }

    companion object {
        // Medidas de widget_estoque_geral.xml: padding 16+16, cabeçalho 20+4, cada linha 8+24.
        fun cabe(altura: Int): Pair<Boolean, Int> {
            val util = altura - 32
            val comCabecalho = (util - 24) / 32
            return if (comCabecalho >= 1) true to comCabecalho.coerceAtMost(6) else false to (util / 32).coerceIn(1, 6)
        }
    }
}

class EscolherRemedioActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val widgetId = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
        setResult(RESULT_CANCELED, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return finish()
        setContentView(R.layout.escolher_remedio)
        val ordem = Collator.getInstance(Locale.forLanguageTag("pt-BR"))
        val itens = TelaInicial.remedios(this).sortedWith { a, b -> ordem.compare(a.getString("nome"), b.getString("nome")) }
        if (itens.isEmpty()) findViewById<TextView>(R.id.texto).text = "Cadastre um remédio no app primeiro."
        val lista = findViewById<LinearLayout>(R.id.lista)
        for (item in itens) {
            val opcao = layoutInflater.inflate(R.layout.escolher_remedio_opcao, lista, false) as TextView
            opcao.text = item.getString("nome")
            opcao.setOnClickListener { escolher(widgetId, item.getInt("id")) }
            lista.addView(opcao)
        }
        findViewById<View>(R.id.cancelar).setOnClickListener { finish() }
    }

    private fun escolher(widgetId: Int, remedioId: Int) {
        getSharedPreferences(TelaInicial.PREFS, MODE_PRIVATE).edit().putInt("remedio_$widgetId", remedioId).apply()
        AppWidgetManager.getInstance(this)
            .updateAppWidget(widgetId, EstoqueWidget.pintar(this, widgetId, TelaInicial.remedios(this)))
        setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
        finish()
    }
}
