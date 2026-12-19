package br.com.remeder.remeder

import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var semaforo: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(SemaforoService.EXTRA)?.let { semaforo?.invokeMethod("toque", it) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "remeder/mapa")
            .setMethodCallHandler { chamada, resposta ->
                val busca = Uri.encode(chamada.arguments as String)
                val mapa = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=$busca"))
                val site = Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com/maps/search/?api=1&query=$busca"))
                startActivity(if (mapa.resolveActivity(packageManager) != null) mapa else site)
                resposta.success(null)
            }
        semaforo = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "remeder/semaforo").apply {
            setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "ligar" -> {
                        SemaforoService.ligar(this@MainActivity, chamada.arguments as Boolean)
                        resposta.success(null)
                    }
                    "toque" -> {
                        resposta.success(intent.getStringExtra(SemaforoService.EXTRA))
                        intent.removeExtra(SemaforoService.EXTRA)
                    }
                    else -> resposta.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "remeder/permissoes")
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "faltando" -> resposta.success(faltando())
                    "ativar" -> {
                        startActivity(intencao(chamada.arguments as String))
                        resposta.success(null)
                    }
                    else -> resposta.notImplemented()
                }
            }
    }

    private fun faltando(): List<String> {
        val alarmes = getSystemService(AlarmManager::class.java)
        val energia = getSystemService(PowerManager::class.java)
        return buildList {
            if (!getSystemService(NotificationManager::class.java).areNotificationsEnabled()) {
                add("notificacoes")
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarmes.canScheduleExactAlarms()) {
                add("alarme")
            }
            if (!energia.isIgnoringBatteryOptimizations(packageName)) add("bateria")
            if (!Settings.canDrawOverlays(this@MainActivity)) add("sobreApps")
        }
    }

    private fun intencao(permissao: String): Intent {
        val pacote = Uri.parse("package:$packageName")
        return when (permissao) {
            "notificacoes" -> Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            "alarme" -> Intent("android.settings.REQUEST_SCHEDULE_EXACT_ALARM", pacote)
            "bateria" -> Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, pacote)
            else -> Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, pacote)
        }
    }
}
