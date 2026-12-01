// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

object Alarms {
    /** How late a reminder may arrive. Reminders are not exact. */
    const val WINDOW = 15 * 60_000L

    /** Wakes at [atMillis] or within [WINDOW] after it. */
    fun set(context: Context, atMillis: Long, intent: PendingIntent) {
        context.getSystemService(AlarmManager::class.java)
            .setWindow(AlarmManager.RTC_WAKEUP, atMillis, WINDOW, intent)
    }

    /**
     * For the end of a focus session: at [atMillis], even while the phone
     * sleeps. Falls back to a late window if Android refuses exact alarms.
     */
    fun setExact(context: Context, atMillis: Long, intent: PendingIntent) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        } else {
            alarms.setWindow(AlarmManager.RTC_WAKEUP, atMillis, 10 * 60_000L, intent)
        }
    }

    fun cancel(context: Context, intent: PendingIntent) {
        context.getSystemService(AlarmManager::class.java).cancel(intent)
    }

    /** A broadcast to our own receiver. */
    fun broadcast(context: Context, action: String): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            0,
            Intent(context, SystemReceiver::class.java).setAction(action),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

    /** Opens the app at [route]. */
    fun open(context: Context, route: String): PendingIntent {
        val intent = Intent(context, MainActivity::class.java)
            // No data URI: Flutter would read it as a deep link.
            .setAction("com.bizcath.bookends.OPEN:$route")
            .putExtra(MainActivity.EXTRA_ROUTE, route)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            )
        return PendingIntent.getActivity(
            context,
            route.hashCode(),
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }

    fun prefs(context: Context) =
        context.getSharedPreferences("bookends_system", Context.MODE_PRIVATE)
}
