package br.com.remeder.remeder

import android.app.Application
import android.os.FileObserver

class RemederApplication : Application() {
    // Referência forte: sem ela o coletor de lixo desliga o observador.
    private var observador: FileObserver? = null

    override fun onCreate() {
        super.onCreate()
        @Suppress("DEPRECATION")
        observador = object : FileObserver(filesDir.path, MOVED_TO) {
            override fun onEvent(event: Int, path: String?) {
                if (path == TelaInicial.ARQUIVO) TelaInicial.atualizar(this@RemederApplication)
            }
        }.also { it.startWatching() }
    }
}
