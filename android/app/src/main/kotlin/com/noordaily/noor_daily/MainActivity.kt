package com.noordaily.noor_daily

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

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
                    "openLink" -> openLink(call.arguments as String, result)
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

    private fun openLink(link: String, result: MethodChannel.Result) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(link)))
            result.success(null)
        } catch (_: ActivityNotFoundException) {
            result.error("no_browser", null, null)
        }
    }

    private fun openVoiceSettings() {
        try {
            startActivity(Intent("com.android.settings.TTS_SETTINGS"))
        } catch (_: ActivityNotFoundException) {
            startActivity(Intent(Settings.ACTION_SETTINGS))
        }
    }
}
