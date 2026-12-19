package br.com.hematsu.multi_timer

import android.app.KeyguardManager
import android.content.Context
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var previewPlayer: MediaPlayer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isDeviceLocked" -> {
                        val keyguard =
                            getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
                        result.success(keyguard.isKeyguardLocked)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL2)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSystemSounds" -> {
                        val ringtoneManager = RingtoneManager(applicationContext).apply {
                            setType(
                                RingtoneManager.TYPE_ALARM or
                                    RingtoneManager.TYPE_NOTIFICATION
                            )
                        }

                        val sounds = mutableListOf<Map<String, String>>()
                        val seenUris = mutableSetOf<String>()

                        ringtoneManager.cursor?.use { cursor ->
                            while (cursor.moveToNext()) {
                                val position = cursor.position
                                val uri = ringtoneManager.getRingtoneUri(position).toString()

                                if (seenUris.add(uri)) {
                                    sounds.add(
                                        mapOf(
                                            "title" to cursor.getString(
                                                RingtoneManager.TITLE_COLUMN_INDEX
                                            ),
                                            "uri" to uri
                                        )
                                    )
                                }
                            }
                        }

                        result.success(sounds.sortedBy { it["title"]?.lowercase() })
                    }

                    "soundExists" -> {
                        val uriText = call.argument<String>("uri")

                        val exists = try {
                            requireNotNull(uriText)
                            contentResolver.openAssetFileDescriptor(
                                Uri.parse(uriText),
                                "r"
                            )?.use { true } ?: false
                        } catch (_: Exception) {
                            false
                        }

                        result.success(exists)
                    }

                    else -> result.notImplemented()
                }
            }

        val previewChannel =
            MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL3)

        previewChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    try {
                        val uriText = requireNotNull(call.argument<String>("uri"))

                        releasePreview()
                        previewPlayer = MediaPlayer().apply {
                            setAudioAttributes(
                                AudioAttributes.Builder()
                                    .setUsage(AudioAttributes.USAGE_MEDIA)
                                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                    .build()
                            )
                            setDataSource(this@MainActivity, Uri.parse(uriText))
                            setOnCompletionListener {
                                releasePreview()
                                previewChannel.invokeMethod("onCompleted", null)
                            }
                            prepare()
                            start()
                        }
                    } catch (_: Exception) {
                        // Falhou: avisa o Dart para a tela sair do estado "tocando".
                        releasePreview()
                        previewChannel.invokeMethod("onCompleted", null)
                    }
                    result.success(null)
                }

                "stop" -> {
                    releasePreview()
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        releasePreview()
        super.onDestroy()
    }

    private fun releasePreview() {
        previewPlayer?.let {
            try {
                it.stop()
            } catch (_: IllegalStateException) {
                // Já parado ou ainda não preparado.
            }
            it.release()
        }
        previewPlayer = null
    }

    companion object {
        private const val CHANNEL = "br.com.hematsu.multi_timer/device_lock"
        private const val CHANNEL2 = "br.com.hematsu.multi_timer/system_sounds"
        private const val CHANNEL3 = "br.com.hematsu.multi_timer/sound_preview"
    }
}