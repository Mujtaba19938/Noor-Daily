package com.noordaily.noor_daily

import android.content.ActivityNotFoundException
import android.content.Intent
import android.provider.Settings
import android.view.WindowManager
import androidx.core.content.FileProvider
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : AudioServiceActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.noordaily.app/phone")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openVoiceSettings" -> {
                        openVoiceSettings()
                        result.success(null)
                    }
                    "version" ->
                        result.success(packageManager.getPackageInfo(packageName, 0).versionName)
                    // Too large for the phone's backup, and easy to download again.
                    "recordingsFolder" -> result.success("${noBackupFilesDir.path}/voice")
                    "updatesFolder" -> result.success("${cacheDir.path}/updates")
                    "install" -> install(call.arguments as String, result)
                    "keepScreenOn" -> {
                        keepScreenOn(call.arguments as Boolean)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // Android shows the bar again after a dialog, the keyboard or another app.
    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) hideNavigationBar()
    }

    /** Swiping up from the bottom shows the phone's buttons for a moment. */
    private fun hideNavigationBar() {
        WindowCompat.getInsetsController(window, window.decorView).apply {
            systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            hide(WindowInsetsCompat.Type.navigationBars())
        }
    }

    /** Opens Android's own question whether to install the downloaded app. */
    private fun install(path: String, result: MethodChannel.Result) {
        val file = File(path)
        if (!file.isFile) return result.error("no_file", null, null)
        try {
            startActivity(
                Intent(Intent.ACTION_VIEW)
                    .setDataAndType(
                        FileProvider.getUriForFile(this, "$packageName.updates", file),
                        "application/vnd.android.package-archive",
                    )
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
            )
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("no_installer", null, null)
        }
    }

    private fun keepScreenOn(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) window.addFlags(flag) else window.clearFlags(flag)
    }

    private fun openVoiceSettings() {
        try {
            startActivity(Intent("com.android.settings.TTS_SETTINGS"))
        } catch (_: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }
}
