package br.com.remeder.remeder

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Handler
import android.os.Looper
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

class ReagendarReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        SemaforoService.religar(context)
        val pendente = goAsync()
        val app = context.applicationContext
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(app)
        loader.ensureInitializationComplete(app, null)
        val engine = FlutterEngine(app)
        MethodChannel(engine.dartExecutor.binaryMessenger, "remeder/reagendar")
            .setMethodCallHandler { _, resposta ->
                resposta.success(null)
                Handler(Looper.getMainLooper()).post {
                    engine.destroy()
                    pendente.finish()
                }
            }
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(loader.findAppBundlePath(), "reagendarEmSegundoPlano"),
        )
    }
}
