// Copyright the BizCath contributors.
package com.bizcath.bookends

import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

/**
 * When things happen. Nothing here touches Android, so it can be tested by
 * itself. Times of day are minutes after midnight; local wall-clock times are
 * written "yyyy-MM-ddTHH:mm".
 */
object Schedule {
    /** A day runs from 04:00 to 03:59. */
    const val DAY_START_HOUR = 4

    fun stamp(millis: Long): String =
        SimpleDateFormat("yyyy-MM-dd'T'HH:mm", Locale.US).format(Date(millis))

    /** The day a moment belongs to, "yyyy-MM-dd". */
    fun dayOf(millis: Long): String {
        val time = at(millis)
        if (time.get(Calendar.HOUR_OF_DAY) < DAY_START_HOUR) {
            time.add(Calendar.DAY_OF_MONTH, -1)
        }
        return SimpleDateFormat("yyyy-MM-dd", Locale.US).format(time.time)
    }

    /**
     * True if reminders are quiet on [today]: from [pausedFrom] on, both
     * "yyyy-MM-dd". With no such day they are never paused. The dates read the
     * same in order as they do in time.
     */
    fun paused(today: String, pausedFrom: String?): Boolean =
        pausedFrom != null && today >= pausedFrom

    /** The next time after [now] that the clock reads [minutes]. */
    fun nextTime(now: Long, minutes: Int): Long {
        val next = at(now).apply {
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (next.timeInMillis <= now) next.add(Calendar.DAY_OF_MONTH, 1)
        return next.timeInMillis
    }

    /**
     * True if a reminder set for [dueAt] has fallen due but may still be on its
     * way, so setting alarms again would lose it.
     */
    fun stillComing(now: Long, dueAt: Long, window: Long): Boolean {
        val late = now - dueAt
        return late >= 0 && late < window
    }

    /** Whether [stamp] is at or after the evening time of its day. */
    fun isEvening(stamp: String, eveningMinutes: Int): Boolean {
        val minutes = stamp.substring(11, 13).toInt() * 60 +
            stamp.substring(14, 16).toInt()
        return intoDay(minutes) >= intoDay(eveningMinutes)
    }

    /** Which of the dated entries, starting at [froms], is showing at [now]. */
    fun current(froms: List<String>, now: String): Int =
        froms.indexOfLast { it <= now }

    /**
     * When the widget next changes. Up to [coveredUntil] that is the next
     * dated entry; from then on, every 04:00 and every evening time, for as
     * long as the widget is there. Null if it will never change.
     */
    fun nextChange(
        now: Long,
        froms: List<String>,
        coveredUntil: String?,
        eveningMinutes: Int?,
    ): Long? {
        val stamped = stamp(now)
        val dated = froms.firstOrNull { it > stamped }
        if (dated != null) {
            return SimpleDateFormat("yyyy-MM-dd'T'HH:mm", Locale.US)
                .parse(dated)?.time
        }
        if (coveredUntil == null || eveningMinutes == null) return null
        return minOf(
            nextTime(now, DAY_START_HOUR * 60),
            nextTime(now, eveningMinutes),
        )
    }

    private fun intoDay(minutes: Int) =
        Math.floorMod(minutes - DAY_START_HOUR * 60, 24 * 60)

    private fun at(millis: Long): Calendar =
        Calendar.getInstance().apply { timeInMillis = millis }
}
