// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context

/** The two daily reminders. There are no others. */
object Reminders {
    private enum class Kind(val id: Int, val text: Int, val route: String) {
        morning(1, R.string.reminder_morning, "/morning"),
        evening(2, R.string.reminder_evening, "/evening"),
    }

    private const val ACTION = "com.bizcath.bookends.REMIND."
    private const val CHANNEL = "reminders"
    private const val DONE = "done_"
    private const val AT = "at_"
    private const val MINUTES = "minutes_"
    private const val PAUSED_FROM = "paused_from"

    /**
     * Times are minutes after midnight, null meaning switched off. The "done"
     * values are the day, "yyyy-MM-dd", whose moment has been completed.
     * From the day [pausedFrom] on, nothing is shown or set: the app has not
     * been visited for a week. The next visit sends a new schedule.
     */
    fun save(
        context: Context,
        morning: Int?,
        evening: Int?,
        morningDone: String?,
        eveningDone: String?,
        pausedFrom: String?,
    ) {
        Alarms.prefs(context).edit()
            .putInt(Kind.morning.name, morning ?: -1)
            .putInt(Kind.evening.name, evening ?: -1)
            .putString(DONE + Kind.morning.name, morningDone)
            .putString(DONE + Kind.evening.name, eveningDone)
            .putString(PAUSED_FROM, pausedFrom)
            .apply()
        for (kind in Kind.entries) schedule(context, kind, keepDue = true)
    }

    /** After a reboot and when the clock or time zone changes. */
    fun scheduleAll(context: Context) {
        for (kind in Kind.entries) schedule(context, kind, keepDue = false)
    }

    /**
     * With [keepDue], a reminder whose time has come but which Android has not
     * delivered yet is left alone, so opening the app does not lose it.
     */
    private fun schedule(context: Context, kind: Kind, keepDue: Boolean) {
        val prefs = Alarms.prefs(context)
        val intent = Alarms.broadcast(context, ACTION + kind.name)
        val minutes = prefs.getInt(kind.name, -1)
        if (minutes < 0 || isPaused(prefs)) {
            Alarms.cancel(context, intent)
            prefs.edit().remove(AT + kind.name).apply()
            return
        }
        val dueAt = prefs.getLong(AT + kind.name, 0)
        val now = System.currentTimeMillis()
        if (keepDue &&
            prefs.getInt(MINUTES + kind.name, -1) == minutes &&
            Schedule.stillComing(now, dueAt, Alarms.WINDOW)
        ) {
            return
        }
        val next = Schedule.nextTime(now, minutes)
        prefs.edit()
            .putLong(AT + kind.name, next)
            .putInt(MINUTES + kind.name, minutes)
            .apply()
        Alarms.set(context, next, intent)
    }

    private fun isPaused(prefs: android.content.SharedPreferences) =
        Schedule.paused(
            Schedule.dayOf(System.currentTimeMillis()),
            prefs.getString(PAUSED_FROM, null),
        )

    /** True if [action] was a reminder falling due. */
    fun onAlarm(context: Context, action: String): Boolean {
        if (!action.startsWith(ACTION)) return false
        val kind = Kind.valueOf(action.removePrefix(ACTION))
        val prefs = Alarms.prefs(context)
        val done = prefs.getString(DONE + kind.name, null)
        if (done != Schedule.dayOf(System.currentTimeMillis()) && !isPaused(prefs)) {
            show(context, kind.name)
        }
        schedule(context, kind, keepDue = false)
        return true
    }

    /** Cancels both reminders. */
    fun cancel(context: Context) {
        for (kind in Kind.entries) {
            Alarms.cancel(context, Alarms.broadcast(context, ACTION + kind.name))
        }
    }

    fun show(context: Context, name: String) {
        val kind = Kind.valueOf(name)
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL,
                context.getString(R.string.channel_reminders),
                NotificationManager.IMPORTANCE_DEFAULT,
            ),
        )
        val notification = Notification.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(context.getString(kind.text))
            .setStyle(Notification.BigTextStyle())
            .setContentIntent(Alarms.open(context, kind.route))
            .setAutoCancel(true)
            .build()
        manager.notify(kind.id, notification)
    }
}
