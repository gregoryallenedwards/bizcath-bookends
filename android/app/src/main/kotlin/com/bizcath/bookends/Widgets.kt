// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

/**
 * The widgets only display. Dart works out what the main widget says and from
 * when, as a list of entries with local wall-clock times.
 */
object Widgets {
    const val ACTION_REFRESH = "com.bizcath.bookends.WIDGETS"
    private const val KEY = "widgets"

    fun publish(context: Context, plan: String) {
        Alarms.prefs(context).edit().putString(KEY, plan).apply()
        refresh(context)
    }

    fun refresh(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val main = manager.getAppWidgetIds(
            ComponentName(context, MainWidget::class.java),
        )
        if (main.isNotEmpty()) manager.updateAppWidget(main, mainViews(context))
        val steady = manager.getAppWidgetIds(
            ComponentName(context, SteadyWidget::class.java),
        )
        if (steady.isNotEmpty()) {
            manager.updateAppWidget(steady, steadyViews(context))
        }
        scheduleNext(context)
    }

    /** Cancels the wake for the next change. */
    fun cancel(context: Context) {
        Alarms.cancel(context, Alarms.broadcast(context, ACTION_REFRESH))
    }

    /** What the app last sent, or null: none yet, or an older build's list. */
    private fun plan(context: Context): JSONObject? {
        val text = Alarms.prefs(context).getString(KEY, null) ?: return null
        return runCatching { JSONObject(text) }.getOrNull()
    }

    private fun entries(plan: JSONObject?): List<JSONObject> {
        val array = plan?.optJSONArray("entries") ?: return emptyList()
        return List(array.length()) { array.getJSONObject(it) }
    }

    private fun text(plan: JSONObject?, key: String): String? =
        if (plan == null || plan.isNull(key)) null else plan.getString(key)

    private fun evening(plan: JSONObject?): Int? =
        if (plan == null || plan.isNull("eveningMinutes")) {
            null
        } else {
            plan.getInt("eveningMinutes")
        }

    /**
     * Wakes when the widget next changes, such as at the evening time. Each wake
     * sets the next, so the widget keeps turning over whether or not the app is
     * opened.
     */
    private fun scheduleNext(context: Context) {
        val plan = plan(context)
        val next = Schedule.nextChange(
            System.currentTimeMillis(),
            entries(plan).map { it.getString("from") },
            text(plan, "coveredUntil"),
            evening(plan),
        )
        if (next == null) {
            cancel(context)
        } else {
            Alarms.set(context, next, Alarms.broadcast(context, ACTION_REFRESH))
        }
    }

    /** The entry for this moment: a dated one, or past those, the usual one. */
    private fun entryNow(context: Context): JSONObject? {
        val plan = plan(context) ?: return null
        val now = Schedule.stamp(System.currentTimeMillis())
        val until = text(plan, "coveredUntil")
        val evening = evening(plan)
        if (until != null && evening != null && now >= until) {
            val kind = if (Schedule.isEvening(now, evening)) {
                "laterEvening"
            } else {
                "laterMorning"
            }
            return plan.optJSONObject(kind)
        }
        val dated = entries(plan)
        return dated.getOrNull(
            Schedule.current(dated.map { it.getString("from") }, now),
        )
    }

    fun mainViews(context: Context): RemoteViews {
        val entry = entryNow(context)
        fun text(key: String, fallback: String = "") =
            entry?.optString(key, fallback) ?: fallback

        val dark = entry?.optBoolean("dark") == true
        val cocoa = text("who") == "cocoa"
        val views = RemoteViews(context.packageName, R.layout.widget_main)
        val ink = context.getColor(
            if (dark) R.color.widget_ink_dark else R.color.widget_ink,
        )
        views.setInt(
            R.id.widget_root,
            "setBackgroundResource",
            if (dark) R.drawable.widget_background_dark else R.drawable.widget_background,
        )
        views.setImageViewResource(
            R.id.widget_figure,
            if (cocoa) R.drawable.widget_cocoa else R.drawable.widget_toast,
        )
        views.setInt(R.id.widget_figure, "setColorFilter", ink)
        views.setContentDescription(
            R.id.widget_figure,
            context.getString(
                if (cocoa) {
                    R.string.widget_cocoa_description
                } else {
                    R.string.widget_toast_description
                },
            ),
        )
        val values = mapOf(
            R.id.widget_name to context.getString(
                if (cocoa) R.string.widget_cocoa_badge else R.string.widget_toast_badge,
            ),
            R.id.widget_title to
                text("title", context.getString(R.string.widget_tap_to_start)),
            R.id.widget_body to text("body"),
            R.id.widget_footer to text("footer"),
        )
        for ((id, value) in values) {
            views.setTextViewText(id, value)
            views.setTextColor(id, ink)
            views.setViewVisibility(id, if (value.isEmpty()) View.GONE else View.VISIBLE)
        }
        views.setOnClickPendingIntent(
            R.id.widget_root,
            Alarms.open(context, text("route", "/morning")),
        )
        return views
    }

    fun steadyViews(context: Context): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_steady)
        val buttons = mapOf(
            R.id.widget_breathe to "/steady/breathe?minutes=1",
            R.id.widget_ground to "/steady/ground?minutes=3",
            R.id.widget_refocus to "/steady/refocus?minutes=3",
        )
        for ((id, route) in buttons) {
            views.setOnClickPendingIntent(id, Alarms.open(context, route))
        }
        return views
    }
}

class MainWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        Widgets.refresh(context)
    }
}

class SteadyWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        Widgets.refresh(context)
    }
}
