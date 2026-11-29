// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent

/** Shown only while a focus session is running. */
object FocusNotification {
    private const val ID = 3
    private const val CHANNEL = "focus"

    fun show(context: Context, millisLeft: Long, paused: Boolean) {
        val manager = context.getSystemService(NotificationManager::class.java)
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL,
                "Focus session",
                NotificationManager.IMPORTANCE_LOW,
            ),
        )
        // Brings the app back as it was, on the running session.
        val back = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java)
                .setAction(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_LAUNCHER)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = Notification.Builder(context, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(if (paused) "Focus session paused" else "Focus session")
            .setContentIntent(back)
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

    fun hide(context: Context) {
        context.getSystemService(NotificationManager::class.java).cancel(ID)
    }
}
