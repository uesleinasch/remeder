package br.com.remeder.remeder

import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Intent
import android.location.Geocoder
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var semaforo: MethodChannel? = null
    private var arquivoPendente: Pair<Int, MethodChannel.Result>? = null
    private var arquivoLocal: String? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(SemaforoService.EXTRA)?.let { semaforo?.invokeMethod("toque", it) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "remeder/mapa")
            .setMethodCallHandler { chamada, resposta ->
                val destino = chamada.arguments as String
                when (chamada.method) {
                    "abrir" -> {
                        val busca = Uri.encode(destino)
                        val mapa = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=$busca"))
                        val site = Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com/maps/search/?api=1&query=$busca"))
                        startActivity(if (mapa.resolveActivity(packageManager) != null) mapa else site)
                        resposta.success(null)
                    }
                    "coordenadas" -> Thread {
                        val ponto = try {
                            @Suppress("DEPRECATION")
                            Geocoder(this).getFromLocationName(destino, 1)?.firstOrNull()
                                ?.let { listOf(it.latitude, it.longitude) }
                        } catch (e: Exception) {
                            null
                        }
                        runOnUiThread { resposta.success(ponto) }
                    }.start()
                    else -> resposta.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "remeder/backup")
            .setMethodCallHandler { chamada, resposta ->
                val pedido = when (chamada.method) {
                    "salvar" -> SALVAR to Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .setType("application/octet-stream")
                        .putExtra(Intent.EXTRA_TITLE, chamada.argument<String>("nome"))
                    "abrir" -> ABRIR to Intent(Intent.ACTION_OPEN_DOCUMENT).setType("*/*")
                    else -> return@setMethodCallHandler resposta.notImplemented()
                }
                arquivoPendente?.second?.let { it.error("ocupado", null, null) }
                arquivoLocal = chamada.argument<String>(if (pedido.first == SALVAR) "origem" else "destino")
                arquivoPendente = pedido.first to resposta
                startActivityForResult(pedido.second.addCategory(Intent.CATEGORY_OPENABLE), pedido.first)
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

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        val (pedido, resposta) = arquivoPendente?.takeIf { it.first == requestCode } ?: return
        arquivoPendente = null
        val uri = data?.data
        val local = File(arquivoLocal!!)
        if (resultCode != RESULT_OK || uri == null) {
            resposta.success(if (pedido == SALVAR) false else null)
            return
        }
        try {
            if (pedido == SALVAR) {
                contentResolver.openOutputStream(uri, "wt")!!.use { saida ->
                    local.inputStream().use { it.copyTo(saida) }
                }
                resposta.success(true)
            } else {
                contentResolver.openInputStream(uri)!!.use { entrada ->
                    local.outputStream().use { entrada.copyTo(it) }
                }
                resposta.success(local.path)
            }
        } catch (e: Exception) {
            resposta.error("arquivo", e.message, null)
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
            "camera" -> Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pacote)
            else -> Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, pacote)
        }
    }

    companion object {
        private const val SALVAR = 41
        private const val ABRIR = 42
    }
}
