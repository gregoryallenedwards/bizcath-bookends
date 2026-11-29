// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import java.util.Calendar

/** The two daily reminders. There are no others. */
object Reminders {
    private enum class Kind(val id: Int, val text: String, val route: String) {
        morning(1, "Toast is up. How are you this morning?", "/morning"),
        evening(2, "Cocoa's here when you're ready.", "/evening"),
    }

    private const val ACTION = "com.bizcath.bookends.REMIND."
    private const val CHANNEL = "reminders"

    /** Minutes after midnight; null means switched off. */
    fun save(context: Context, morning: Int?, evening: Int?) {
        Alarms.prefs(context).edit()
            .putInt(Kind.morning.name, morning ?: -1)
            .putInt(Kind.evening.name, evening ?: -1)
            .apply()
        scheduleAll(context)
    }

    /** Also run after a reboot and when the clock or time zone changes. */
    fun scheduleAll(context: Context) {
        for (kind in Kind.entries) schedule(context, kind)
    }

    private fun schedule(context: Context, kind: Kind) {
        val intent = Alarms.broadcast(context, ACTION + kind.name)
        val minutes = Alarms.prefs(context).getInt(kind.name, -1)
        if (minutes < 0) {
            Alarms.cancel(context, intent)
            return
        }
        val next = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_MONTH, 1)
            }
        }
        Alarms.set(context, next.timeInMillis, intent)
    }

    /** True if [action] was a reminder falling due. */
    fun onAlarm(context: Context, action: String): Boolean {
        if (!action.startsWith(ACTION)) return false
        val kind = Kind.valueOf(action.removePrefix(ACTION))
        show(context, kind.name)
        schedule(context, kind)
        return true
    }

    fun show(context: Context, name: String) {
        val kind = Kind.valueOf(name)
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL,
                "Morning and evening reminders",
                NotificationManager.IMPORTANCE_DEFAULT,
            ),
        )
        val notification = Notification.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(kind.text)
            .setStyle(Notification.BigTextStyle())
            .setContentIntent(Alarms.open(context, kind.route))
            .setAutoCancel(true)
            .build()
        manager.notify(kind.id, notification)
    }
}
