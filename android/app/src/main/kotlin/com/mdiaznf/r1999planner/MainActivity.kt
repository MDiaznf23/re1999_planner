package com.mdiaznf.r1999planner

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Jembatan kecil ke sistem Android:
 * membuka game, info merek HP, dan layar pengaturan baterai/autostart.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "re1999/sistem").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "bukaApp" -> result.success(bukaApp(call.argument<String>("paket") ?: ""))
                    "adaApp" -> result.success(adaApp(call.argument<String>("paket") ?: ""))
                    "merek" -> result.success(Build.MANUFACTURER.lowercase())
                    "bebasBaterai" -> result.success(bebasBaterai())
                    "mintaBebasBaterai" -> result.success(mintaBebasBaterai())
                    "bukaInfoApp" -> result.success(bukaInfoApp())
                    "bukaAutostart" -> result.success(bukaAutostart())
                    "layarNyala" -> {
                        val nyala = call.argument<Boolean>("nyala") ?: false
                        runOnUiThread {
                            if (nyala) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                            else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.success(false)
            }
        }
    }

    private fun adaApp(paket: String): Boolean =
        paket.isNotEmpty() && packageManager.getLaunchIntentForPackage(paket) != null

    private fun bukaApp(paket: String): Boolean {
        val intent = packageManager.getLaunchIntentForPackage(paket) ?: return false
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
        return true
    }

    private fun bebasBaterai(): Boolean {
        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
        return pm.isIgnoringBatteryOptimizations(packageName)
    }

    private fun mintaBebasBaterai(): Boolean {
        if (bebasBaterai()) return true
        return coba(Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS, Uri.parse("package:$packageName"))) ||
            coba(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)) ||
            bukaInfoApp()
    }

    private fun bukaInfoApp(): Boolean =
        coba(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")))

    /** Layar autostart khusus merek. true kalau layar khusus berhasil dibuka. */
    private fun bukaAutostart(): Boolean {
        val kandidat = listOf(
            // Xiaomi / Redmi / POCO (MIUI & HyperOS)
            ComponentName("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
            // OPPO / realme / OnePlus (ColorOS)
            ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
            ComponentName("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"),
            ComponentName("com.oplus.safecenter", "com.oplus.safecenter.permission.startup.StartupAppListActivity"),
            // vivo / iQOO
            ComponentName("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
            ComponentName("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.BgStartUpManager"),
            // Huawei / Honor
            ComponentName("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            ComponentName("com.hihonor.systemmanager", "com.hihonor.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
            // Infinix / Tecno / itel
            ComponentName("com.transsion.phonemaster", "com.cyin.himgr.autostart.AutoStartActivity"),
        )
        for (c in kandidat) {
            if (coba(Intent().setComponent(c))) return true
        }
        return false
    }

    private fun coba(intent: Intent): Boolean = try {
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        startActivity(intent)
        true
    } catch (e: Exception) {
        false
    }
}
