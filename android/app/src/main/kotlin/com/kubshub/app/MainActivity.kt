package com.kubshub.app

import android.app.WallpaperManager
import android.content.Intent
import android.graphics.BitmapFactory
import android.net.Uri
import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private var picking: MethodChannel.Result? = null
    private var launchUri: String? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        launchUri = intent?.dataString
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        launchUri = intent.dataString
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 7) return
        val result = picking ?: return
        picking = null
        val uri = data?.data ?: return result.success(null)
        Thread {
            try {
                val file = File(cacheDir, "upload_${System.currentTimeMillis()}")
                contentResolver.openInputStream(uri)!!.use { input -> file.outputStream().use { input.copyTo(it) } }
                runOnUiThread { result.success(file.path) }
            } catch (e: Exception) {
                runOnUiThread { result.error("pick", e.message, null) }
            }
        }.start()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kubshub/native").setMethodCallHandler { call, result ->
            when (call.method) {
                "share" -> {
                    val send = Intent(Intent.ACTION_SEND).setType("text/plain")
                        .putExtra(Intent.EXTRA_TEXT, call.arguments as String)
                    startActivity(Intent.createChooser(send, "Share"))
                    result.success(null)
                }
                "setWallpaper" -> {
                    val bytes = call.arguments as ByteArray
                    Thread {
                        try {
                            val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)!!
                            WallpaperManager.getInstance(applicationContext).setBitmap(bitmap)
                            runOnUiThread { result.success(null) }
                        } catch (e: Throwable) {
                            runOnUiThread { result.error("wallpaper", e.message, null) }
                        }
                    }.start()
                }
                "open" -> {
                    startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)))
                    result.success(null)
                }
                "pick" -> {
                    picking = result
                    startActivityForResult(Intent(Intent.ACTION_GET_CONTENT).setType(call.arguments as String), 7)
                }
                "launchUri" -> {
                    result.success(launchUri)
                    launchUri = null
                }
                else -> result.notImplemented()
            }
        }
    }
}
