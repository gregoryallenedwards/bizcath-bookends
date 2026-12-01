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

    /** The session was stopped: nothing is left showing or scheduled. */
    fun hide(context: Context) {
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
        // The alarm may already have said so: leave that one, to buzz once.
        Alarms.cancel(context, Alarms.broadcast(context, DONE_ACTION))
        context.getSystemService(NotificationManager::class.java).cancel(ID)
        showDone(context)
    }

    /** True if [action] was the end of a session falling due. */
    fun onAlarm(context: Context, action: String): Boolean {
        if (action != DONE_ACTION) return false
        context.getSystemService(NotificationManager::class.java).cancel(ID)
        showDone(context)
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
