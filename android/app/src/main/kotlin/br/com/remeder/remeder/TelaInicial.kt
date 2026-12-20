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

    fun situacao(v: RemoteViews, item: JSONObject, verde: Int, vermelho: Int, aviso: Int, texto: Int, chave: String) {
        val alerta = item.optBoolean("alerta")
        val semMedidor = item.isNull("nivel")
        v.setViewVisibility(verde, if (semMedidor || alerta) View.GONE else View.VISIBLE)
        v.setViewVisibility(vermelho, if (semMedidor || !alerta) View.GONE else View.VISIBLE)
        if (!semMedidor) v.setProgressBar(if (alerta) vermelho else verde, 100, item.getInt("nivel"), false)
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
        val v = RemoteViews(context.packageName, R.layout.widget_semaforo).apply {
            setImageViewResource(R.id.rato, desenho)
            setInt(R.id.circulo, "setBackgroundResource", circulo)
            setInt(R.id.rotulo, "setBackgroundResource", selo)
            setTextViewText(R.id.rotulo, texto)
            setTextColor(R.id.rotulo, s?.getLong("frente")?.toInt() ?: Color.WHITE)
            setContentDescription(R.id.raiz, "Remeder: $texto. Toque para abrir.")
            setOnClickPendingIntent(R.id.raiz, TelaInicial.abrirApp(context, "semaforo", payload))
        }
        mgr.updateAppWidget(ids, v)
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

    override fun onDeleted(context: Context, ids: IntArray) {
        val prefs = context.getSharedPreferences(TelaInicial.PREFS, Context.MODE_PRIVATE).edit()
        for (id in ids) prefs.remove("remedio_$id")
        prefs.apply()
    }

    companion object {
        fun pintar(context: Context, widgetId: Int, itens: List<JSONObject>): RemoteViews {
            val v = RemoteViews(context.packageName, R.layout.widget_estoque)
            val remedioId = TelaInicial.remedioDoWidget(context, widgetId)
            val item = itens.firstOrNull { it.getInt("id") == remedioId }
            if (item == null) {
                v.setTextViewText(R.id.nome, "Escolha o remédio")
                v.setViewVisibility(R.id.quantidade, View.GONE)
                v.setViewVisibility(R.id.medidor_verde, View.GONE)
                v.setViewVisibility(R.id.medidor_vermelho, View.GONE)
                v.setViewVisibility(R.id.aviso, View.GONE)
                v.setTextViewText(R.id.situacao, "Toque para escolher")
                v.setTextColor(R.id.situacao, 0xFF404943.toInt())
                v.setContentDescription(R.id.raiz, "Remeder: toque para escolher o remédio.")
                v.setOnClickPendingIntent(
                    R.id.raiz,
                    PendingIntent.getActivity(
                        context,
                        0,
                        Intent(context, EscolherRemedioActivity::class.java)
                            .setAction("br.com.remeder.remeder.ESCOLHER.$widgetId")
                            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
                return v
            }
            val nome = item.getString("nome")
            v.setTextViewText(R.id.nome, nome)
            v.setViewVisibility(R.id.quantidade, View.VISIBLE)
            v.setTextViewText(R.id.numero, item.getString("numero"))
            v.setTextViewText(R.id.unidade, item.getString("unidade"))
            TelaInicial.situacao(v, item, R.id.medidor_verde, R.id.medidor_vermelho, R.id.aviso, R.id.situacao, "situacao")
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
    )

    override fun onUpdate(context: Context, mgr: AppWidgetManager, ids: IntArray) {
        val itens = TelaInicial.remedios(context)
        val v = RemoteViews(context.packageName, R.layout.widget_estoque_geral)
        v.setTextViewText(R.id.total, if (itens.size == 1) "1 remédio" else "${itens.size} remédios")
        v.setViewVisibility(R.id.vazio, if (itens.isEmpty()) View.VISIBLE else View.GONE)
        for ((i, l) in linhas.withIndex()) {
            val item = itens.getOrNull(i)
            v.setViewVisibility(l[0], if (item == null) View.GONE else View.VISIBLE)
            if (item == null) continue
            v.setTextViewText(l[1], item.getString("nome"))
            TelaInicial.situacao(v, item, l[2], l[3], l[4], l[5], "curto")
        }
        v.setContentDescription(
            R.id.raiz,
            "Estoque: " + itens.take(linhas.size).joinToString("; ") { "${it.getString("nome")}, ${it.getString("situacao")}" } +
                ". Toque para abrir.",
        )
        v.setOnClickPendingIntent(R.id.raiz, TelaInicial.abrirApp(context, "geral", null))
        mgr.updateAppWidget(ids, v)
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
