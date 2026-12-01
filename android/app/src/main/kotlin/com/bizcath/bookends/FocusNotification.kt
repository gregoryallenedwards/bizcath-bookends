// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent

/**
 * The ongoing notification while a focus session runs, and the one-off "Session
 * done" at its end. There is no foreground service.
 */
object FocusNotification {
    private const val ID = 3
    private const val CHANNEL = "focus"
    private const val DONE_ID = 4
    // A channel cannot be changed once made, so a new one carries the buzz.
    private const val DONE_CHANNEL = "focus_done_buzz"
    private const val SILENT_DONE_CHANNEL = "focus_done"
    private const val DONE_ACTION = "com.bizcath.bookends.FOCUS_DONE"
    private const val ENDS_AT = "focus_ends_at"
    private const val HELD = "focus_held"

    fun show(context: Context, millisLeft: Long, paused: Boolean) {
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL,
                context.getString(R.string.channel_focus),
                NotificationManager.IMPORTANCE_LOW,
            ),
        )
        manager.cancel(DONE_ID)
        // Remembered, so a restart can set all this again.
        Alarms.prefs(context).edit()
            .putLong(ENDS_AT, if (paused) 0 else System.currentTimeMillis() + millisLeft)
            .putLong(HELD, if (paused) millisLeft else 0)
            .apply()
        // The end is announced even if Android closes the app. Not while paused.
        val done = Alarms.broadcast(context, DONE_ACTION)
        if (paused) {
            Alarms.cancel(context, done)
        } else {
            Alarms.setExact(context, System.currentTimeMillis() + millisLeft, done)
        }
        val builder = Notification.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(
                context.getString(
                    if (paused) R.string.focus_paused_title else R.string.focus_title,
                ),
            )
            .setContentIntent(back(context))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
        if (!paused) {
            builder
                .setWhen(System.currentTimeMillis() + millisLeft)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)
                .setShowWhen(true)
                // Goes by itself even if the app has been closed.
                .setTimeoutAfter(millisLeft)
        }
        manager.notify(ID, builder.build())
    }

    /**
     * After a restart, an app update or a change of clock: the notification and
     * the end alarm of a running session are set again. One that ended while the
     * phone was off is left for the app to show.
     */
    fun restore(context: Context) {
        val prefs = Alarms.prefs(context)
        val held = prefs.getLong(HELD, 0)
        val endsAt = prefs.getLong(ENDS_AT, 0)
        val left = endsAt - System.currentTimeMillis()
        when {
            held > 0 -> show(context, held, paused = true)
            endsAt > 0 && left > 0 -> show(context, left, paused = false)
            endsAt > 0 -> forget(context)
        }
    }

    private fun forget(context: Context) {
        Alarms.prefs(context).edit().remove(ENDS_AT).remove(HELD).apply()
    }

    /** The session was stopped: nothing is left showing or scheduled. */
    fun hide(context: Context) {
        forget(context)
        Alarms.cancel(context, Alarms.broadcast(context, DONE_ACTION))
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.cancel(ID)
        manager.cancel(DONE_ID)
    }

    /** The session ended while the app was running. */
    fun finish(context: Context, appInFront: Boolean) {
        if (appInFront) {
            hide(context)
            return
        }
        forget(context)
        // The alarm may already have said so: leave that one, to buzz once.
        Alarms.cancel(context, Alarms.broadcast(context, DONE_ACTION))
        context.getSystemService(NotificationManager::class.java).cancel(ID)
        showDone(context)
    }

    /** True if [action] was the end of a session falling due. */
    fun onAlarm(context: Context, action: String): Boolean {
        if (action != DONE_ACTION) return false
        forget(context)
        context.getSystemService(NotificationManager::class.java).cancel(ID)
        // No buzz while the app is on screen.
        if (!MainActivity.inFront) showDone(context)
        return true
    }

    private fun showDone(context: Context) {
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.deleteNotificationChannel(SILENT_DONE_CHANNEL)
        val channel = NotificationChannel(
            DONE_CHANNEL,
            context.getString(R.string.channel_focus_done),
            NotificationManager.IMPORTANCE_HIGH,
        )
        channel.enableVibration(true)
        channel.vibrationPattern = longArrayOf(0, 500, 250, 500)
        manager.createNotificationChannel(channel)
        manager.notify(
            DONE_ID,
            Notification.Builder(context, DONE_CHANNEL)
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(context.getString(R.string.session_done))
                .setContentIntent(back(context))
                .setAutoCancel(true)
                .setCategory(Notification.CATEGORY_ALARM)
                .setOnlyAlertOnce(true)
                .build(),
        )
    }

    /** Brings the app back as it was. */
    private fun back(context: Context): PendingIntent = PendingIntent.getActivity(
        context,
        0,
        Intent(context, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_IMMUTABLE,
    )
}
