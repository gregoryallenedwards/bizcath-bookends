// Copyright the BizCath contributors.
//
// Plain checks of Schedule.kt, run by `./gradlew app:scheduleTest`. No test
// library: the usual ones are not under a licence this project takes.
package com.bizcath.bookends

import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

private fun millis(stamp: String): Long =
    SimpleDateFormat("yyyy-MM-dd'T'HH:mm", Locale.US).parse(stamp)!!.time

private var checks = 0

private fun same(expected: Any?, actual: Any?, what: String) {
    checks++
    check(expected == actual) { "$what: expected $expected, got $actual" }
}

private const val SEVEN_THIRTY = 7 * 60 + 30
private const val NINE_THIRTY_PM = 21 * 60 + 30
private const val WINDOW = 15 * 60_000L

private fun days() {
    same("2026-11-26", Schedule.dayOf(millis("2026-11-27T03:59")), "before 04:00")
    same("2026-11-27", Schedule.dayOf(millis("2026-11-27T04:00")), "at 04:00")
}

private fun nextTimes() {
    fun next(now: String, minutes: Int) =
        Schedule.stamp(Schedule.nextTime(millis(now), minutes))
    same("2026-11-26T07:30", next("2026-11-26T07:29", SEVEN_THIRTY), "later today")
    same("2026-11-27T07:30", next("2026-11-26T07:30", SEVEN_THIRTY), "that minute")
    same("2027-01-01T07:30", next("2026-12-31T20:00", SEVEN_THIRTY), "year end")
}

private fun summerTime() {
    // Clocks go forward on 28 March 2027: the reminder stays at 07:30.
    val next = Schedule.nextTime(millis("2027-03-27T12:00"), SEVEN_THIRTY)
    same("2027-03-28T07:30", Schedule.stamp(next), "spring forward")
    same(18 * 3600_000L + 30 * 60_000L, next - millis("2027-03-27T12:00"), "an hour short")
}

private fun timeZones() {
    val now = millis("2026-11-26T06:00")
    val home = TimeZone.getDefault()
    TimeZone.setDefault(TimeZone.getTimeZone("Asia/Tokyo"))
    val there = Schedule.stamp(Schedule.nextTime(now, SEVEN_THIRTY))
    same("07:30", there.substring(11), "local time wherever the phone is")
    TimeZone.setDefault(home)
}

private fun pausing() {
    same(false, Schedule.paused("2026-11-26", null), "never paused")
    same(false, Schedule.paused("2026-11-25", "2026-11-26"), "day before")
    same(true, Schedule.paused("2026-11-26", "2026-11-26"), "that day")
    same(true, Schedule.paused("2027-01-02", "2026-12-30"), "across a year end")
}

private fun lateReminders() {
    val due = millis("2026-11-26T07:30")
    same(true, Schedule.stillComing(due, due, WINDOW), "just due")
    same(true, Schedule.stillComing(due + WINDOW - 1, due, WINDOW), "in window")
    same(false, Schedule.stillComing(due + WINDOW, due, WINDOW), "past window")
    same(false, Schedule.stillComing(due - 1, due, WINDOW), "not yet due")
}

private fun evenings() {
    same(false, Schedule.isEvening("2026-11-26T21:29", NINE_THIRTY_PM), "before")
    same(true, Schedule.isEvening("2026-11-26T21:30", NINE_THIRTY_PM), "at")
    same(true, Schedule.isEvening("2026-11-27T03:59", NINE_THIRTY_PM), "past midnight")
    same(false, Schedule.isEvening("2026-11-27T04:00", NINE_THIRTY_PM), "new day")
    same(false, Schedule.isEvening("2026-11-26T23:00", 60), "evening time 01:00")
}

private fun widgetChanges() {
    val froms = listOf("2026-11-26T08:00", "2026-11-26T21:30", "2026-11-27T04:00")
    val until = "2026-11-27T21:30"
    same(-1, Schedule.current(froms, "2026-11-26T07:00"), "before the first")
    same(1, Schedule.current(froms, "2026-11-26T22:00"), "the latest started")

    fun next(now: String, covered: String?, evening: Int?) =
        Schedule.nextChange(millis(now), froms, covered, evening)
            ?.let(Schedule::stamp)
    same("2026-11-26T21:30", next("2026-11-26T09:00", until, NINE_THIRTY_PM), "dated")
    // Past the dated entries it goes on turning over, for good.
    same("2027-03-01T21:30", next("2027-03-01T09:00", until, NINE_THIRTY_PM), "evening")
    same("2027-03-02T04:00", next("2027-03-01T22:00", until, NINE_THIRTY_PM), "new day")
    // Before the first run there is nothing to change to.
    same(null, next("2027-03-01T09:00", null, null), "no plan")
}

fun main() {
    TimeZone.setDefault(TimeZone.getTimeZone("Europe/Paris"))
    days()
    nextTimes()
    summerTime()
    timeZones()
    pausing()
    lateReminders()
    evenings()
    widgetChanges()
    println("Schedule: $checks checks passed")
}
