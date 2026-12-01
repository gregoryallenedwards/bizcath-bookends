// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Our own alarms, and the moments after which alarms have to be set again:
 * reboot, app update, and a change of clock or time zone.
 */
class SystemReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (Reminders.onAlarm(context, action)) {
            Widgets.refresh(context)
            return
        }
        if (FocusNotification.onAlarm(context, action)) return
        when (action) {
            Widgets.ACTION_REFRESH -> Widgets.refresh(context)
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            -> {
                Reminders.scheduleAll(context)
                FocusNotification.restore(context)
                Widgets.refresh(context)
            }
        }
    }
}
