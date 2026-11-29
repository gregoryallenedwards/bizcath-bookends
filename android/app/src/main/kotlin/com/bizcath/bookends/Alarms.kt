// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

object Alarms {
    /**
     * Wakes at [atMillis]. If exact alarms are not allowed it falls back to an
     * inexact one, which can be late.
     */
    fun set(context: Context, atMillis: Long, intent: PendingIntent) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val exact = Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()
        if (exact) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, atMillis, intent)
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
