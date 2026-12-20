package br.com.remeder.remeder

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.FileObserver
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import org.json.JSONArray
import java.io.File
import kotlin.math.abs
import kotlin.math.roundToInt

class SemaforoService : Service() {
    companion object {
        const val ARQUIVO = "semaforo.json"
        const val EXTRA = "semaforo"
        private const val PREFS = "semaforo"
        private const val LIGADO = "ligado"
        private const val CANAL = "semaforo"
        private const val NOTIFICACAO = 9001

        fun ligar(context: Context, sim: Boolean) {
            context.getSharedPreferences(PREFS, MODE_PRIVATE).edit().putBoolean(LIGADO, sim).apply()
            val intencao = Intent(context, SemaforoService::class.java)
            if (!sim || !Settings.canDrawOverlays(context)) {
                context.stopService(intencao)
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intencao)
            } else {
                context.startService(intencao)
            }
        }

        fun religar(context: Context) {
            if (context.getSharedPreferences(PREFS, MODE_PRIVATE).getBoolean(LIGADO, false)) {
                ligar(context, true)
            }
        }
    }

    private lateinit var janela: WindowManager
    private lateinit var raiz: LinearLayout
    private lateinit var circulo: ImageView
    private lateinit var rotulo: TextView
    private lateinit var posicao: WindowManager.LayoutParams
    private val relogio = Handler(Looper.getMainLooper())
    private var observador: FileObserver? = null
    private var payload: String? = null
    private val atualizar = Runnable { mostrar() }
    private val acordar = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = mostrar()
    }

    override fun onBind(intent: Intent?) = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int) = START_STICKY

    override fun onCreate() {
        super.onCreate()
        primeiroPlano()
        janela = getSystemService(WindowManager::class.java)
        montar()
        @Suppress("DEPRECATION")
        observador = object : FileObserver(filesDir.path, CLOSE_WRITE or MOVED_TO) {
            override fun onEvent(event: Int, path: String?) {
                if (path == ARQUIVO) relogio.post(atualizar)
            }
        }.also { it.startWatching() }
        registerReceiver(acordar, IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_TIME_CHANGED)
            addAction(Intent.ACTION_TIMEZONE_CHANGED)
        })
        mostrar()
    }

    override fun onDestroy() {
        observador?.stopWatching()
        unregisterReceiver(acordar)
        relogio.removeCallbacksAndMessages(null)
        janela.removeView(raiz)
        super.onDestroy()
    }

    private fun px(dp: Int) = (dp * resources.displayMetrics.density).roundToInt()

    private fun primeiroPlano() {
        val avisos = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            avisos.createNotificationChannel(
                NotificationChannel(CANAL, "Botão flutuante", NotificationManager.IMPORTANCE_MIN),
            )
        }
        val abrir = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        @Suppress("DEPRECATION")
        val aviso = (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) Notification.Builder(this, CANAL) else Notification.Builder(this))
            .setSmallIcon(R.drawable.ic_notificacao)
            .setContentTitle("Botão flutuante ligado")
            .setContentText("Mostra se há dose na hora ou atrasada")
            .setContentIntent(abrir)
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(NOTIFICACAO, aviso, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICACAO, aviso)
        }
    }

    @SuppressLint("ClickableViewAccessibility")
    private fun montar() {
        circulo = ImageView(this).apply { setPadding(px(14), px(14), px(14), px(14)) }
        rotulo = TextView(this).apply {
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
            typeface = Typeface.DEFAULT_BOLD
            includeFontPadding = false
            // A borda de 2 é desenhada por dentro: 12/6 do quadro + 2.
            setPadding(px(14), px(8), px(14), px(8))
        }
        raiz = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            addView(circulo, LinearLayout.LayoutParams(px(70), px(70)))
            addView(rotulo, LinearLayout.LayoutParams(-2, -2).apply { topMargin = px(8) })
            visibility = View.GONE
            setOnClickListener { abrir() }
        }
        @Suppress("DEPRECATION")
        posicao = WindowManager.LayoutParams(
            -2, -2,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.BOTTOM or Gravity.END
            x = px(16)
            y = px(96)
        }
        val folga = ViewConfiguration.get(this).scaledTouchSlop
        var x0 = 0f
        var y0 = 0f
        var px0 = 0
        var py0 = 0
        var arrastando = false
        raiz.setOnTouchListener { v, e ->
            when (e.action) {
                MotionEvent.ACTION_DOWN -> {
                    x0 = e.rawX; y0 = e.rawY; px0 = posicao.x; py0 = posicao.y; arrastando = false
                }
                MotionEvent.ACTION_MOVE -> {
                    if (abs(e.rawX - x0) > folga || abs(e.rawY - y0) > folga) arrastando = true
                    if (arrastando) {
                        posicao.x = px0 - (e.rawX - x0).toInt()
                        posicao.y = py0 - (e.rawY - y0).toInt()
                        janela.updateViewLayout(raiz, posicao)
                    }
                }
                MotionEvent.ACTION_UP -> if (!arrastando) v.performClick()
            }
            true
        }
        janela.addView(raiz, posicao)
    }

    private fun mostrar() {
        relogio.removeCallbacks(atualizar)
        val arquivo = File(filesDir, ARQUIVO)
        val linha = if (arquivo.exists()) JSONArray(arquivo.readText()) else JSONArray()
        val agora = System.currentTimeMillis()
        var atual = -1
        for (i in 0 until linha.length()) {
            if (linha.getJSONObject(i).getLong("desde") <= agora) atual = i
        }
        if (atual < 0) {
            raiz.visibility = View.GONE
        } else {
            pintar(linha.getJSONObject(atual))
        }
        if (atual + 1 < linha.length()) {
            relogio.postDelayed(atualizar, linha.getJSONObject(atual + 1).getLong("desde") - agora)
        }
    }

    private fun pintar(s: org.json.JSONObject) {
        val fundo = s.getLong("fundo").toInt()
        val frente = s.getLong("frente").toInt()
        val texto = s.getString("rotulo")
        payload = if (s.isNull("payload")) null else s.getString("payload")
        // Linha gravada por versão antiga (sem "rato") até o app reescrever: escolhe pelo rótulo.
        val rato = s.optString("rato").ifEmpty {
            when (texto) { "Em dia" -> "verde"; "Hora da dose" -> "amarelo"; else -> "vermelho" }
        }
        circulo.setImageResource(
            when (rato) {
                "verde" -> R.drawable.rato_verde
                "amarelo" -> R.drawable.rato_amarelo
                else -> R.drawable.rato_vermelho
            },
        )
        circulo.background = GradientDrawable().apply {
            shape = GradientDrawable.OVAL
            setColor(Color.WHITE)
            setStroke(px(4), s.optLong("borda", fundo.toLong()).toInt())
        }
        rotulo.text = texto
        rotulo.setTextColor(frente)
        rotulo.background = GradientDrawable().apply {
            cornerRadius = px(8).toFloat()
            setColor(fundo)
            setStroke(px(2), Color.WHITE)
        }
        raiz.contentDescription = "Remeder: $texto. Toque para abrir."
        raiz.visibility = View.VISIBLE
    }

    private fun abrir() {
        startActivity(
            Intent(this, MainActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                .putExtra(EXTRA, payload ?: ""),
        )
    }
}
