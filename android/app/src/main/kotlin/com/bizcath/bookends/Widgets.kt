// Copyright the BizCath contributors.
package com.bizcath.bookends

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * The widgets only display. Dart works out what the main widget says and from
 * when, as a list of entries with local wall-clock times.
 */
object Widgets {
    const val ACTION_REFRESH = "com.bizcath.bookends.WIDGETS"
    private const val KEY = "widgets"

    private fun clock() = SimpleDateFormat("yyyy-MM-dd'T'HH:mm", Locale.US)

    fun publish(context: Context, entries: String) {
        Alarms.prefs(context).edit().putString(KEY, entries).apply()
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

    private fun entries(context: Context): List<JSONObject> {
        val text = Alarms.prefs(context).getString(KEY, null) ?: return emptyList()
        val array = JSONArray(text)
        return List(array.length()) { array.getJSONObject(it) }
    }

    /** Wakes when the next entry starts, such as at the evening time. */
    private fun scheduleNext(context: Context) {
        val now = clock().format(Date())
        val next = entries(context).firstOrNull { it.getString("from") > now }
            ?: return
        val at = clock().parse(next.getString("from")) ?: return
        Alarms.set(context, at.time, Alarms.broadcast(context, ACTION_REFRESH))
    }

    fun mainViews(context: Context): RemoteViews {
        val now = clock().format(Date())
        val entry = entries(context).lastOrNull { it.getString("from") <= now }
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
