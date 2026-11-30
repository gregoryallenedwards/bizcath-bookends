// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var system: MethodChannel? = null

    /** The screen a reminder or widget asked for, until Dart takes it. */
    private var pendingRoute: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Not when Android is only bringing an old task back.
        val fromHistory =
            intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        if (savedInstanceState == null && !fromHistory) {
            pendingRoute = intent.getStringExtra(EXTRA_ROUTE)
        }
        super.onCreate(savedInstanceState)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra(EXTRA_ROUTE)?.let {
            system?.invokeMethod("openRoute", it)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "com.bizcath.bookends/screen")
            .setMethodCallHandler { call, result ->
                if (call.method == "keepOn") {
                    keepScreenOn(call.arguments == true)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        system = MethodChannel(messenger, "com.bizcath.bookends/system")
        system?.setMethodCallHandler(::onSystemCall)
    }

    private fun keepScreenOn(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) window.addFlags(flag) else window.clearFlags(flag)
    }

    private fun onSystemCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takeRoute" -> {
                result.success(pendingRoute)
                pendingRoute = null
                return
            }
            "scheduleReminders" -> Reminders.save(
                this,
                call.argument<Int>("morningMinutes"),
                call.argument<Int>("eveningMinutes"),
            )
            "requestNotifications" -> requestNotifications()
            "fireReminder" -> Reminders.show(this, call.arguments as String)
            "showFocus" -> FocusNotification.show(
                this,
                call.argument<Number>("millisLeft")!!.toLong(),
                call.argument<Boolean>("paused") == true,
            )
            "hideFocus" -> FocusNotification.hide(this)
            "publishWidgets" -> Widgets.publish(this, call.arguments as String)
            "refreshWidgets" -> Widgets.refresh(this)
            else -> {
                result.notImplemented()
                return
            }
        }
        result.success(null)
    }

    private fun requestNotifications() {
        if (Build.VERSION.SDK_INT < 33) return
        val permission = Manifest.permission.POST_NOTIFICATIONS
        if (checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED) {
            return
        }
        // Ask once. The rationale flag is true after an earlier refusal.
        val prefs = Alarms.prefs(this)
        if (prefs.getBoolean(ASKED, false) ||
            shouldShowRequestPermissionRationale(permission)
        ) {
            return
        }
        prefs.edit().putBoolean(ASKED, true).apply()
        requestPermissions(arrayOf(permission), 1)
    }

    companion object {
        private const val ASKED = "asked_notifications"

        // Not "route": Flutter reads that as its own first screen.
        const val EXTRA_ROUTE = "bookends_route"
    }
}
