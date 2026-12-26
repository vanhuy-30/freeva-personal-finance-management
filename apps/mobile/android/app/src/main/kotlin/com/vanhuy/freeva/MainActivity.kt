package com.vanhuy.freeva

import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }

    // Holiday scenes hold still while the phone saves battery or is hot.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "freeva/power")
            .setMethodCallHandler { call, result ->
                if (call.method == "isSaving") result.success(isSaving()) else result.notImplemented()
            }
    }

    private fun isSaving(): Boolean {
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        val hot = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
            power.currentThermalStatus >= PowerManager.THERMAL_STATUS_SEVERE
        return power.isPowerSaveMode || hot
    }
}
