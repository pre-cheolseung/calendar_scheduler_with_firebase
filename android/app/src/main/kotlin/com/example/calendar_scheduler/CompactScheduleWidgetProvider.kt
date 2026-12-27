package com.example.calendar_scheduler

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class CompactScheduleWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val isDark = WidgetStyleHelper.isDarkTheme(context)
        val alpha = WidgetStyleHelper.getAlpha(context)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.compact_schedule_widget).apply {
                setImageViewResource(
                    R.id.iv_compact_bg,
                    if (isDark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light
                )
                setInt(R.id.iv_compact_bg, "setImageAlpha", alpha)

                setTextColor(R.id.tv_compact_date, Color.parseColor(if (isDark) "#B39DDB" else "#8B62D6"))
                setTextColor(R.id.tv_compact_badge, Color.parseColor(if (isDark) "#A09AA8" else "#6B6475"))
                setTextColor(R.id.tv_compact_next, Color.parseColor(if (isDark) "#F3F0F7" else "#22222A"))

                val dayType = widgetData.getString("today_day_type", "normal")
                setTextColor(R.id.tv_compact_date, WidgetStyleHelper.getDayHeaderColor(dayType, isDark))
//                val dateText = widgetData.getString("compact_date", null)?.takeIf { it.isNotEmpty() }
//                    ?: widgetData.getString("widget_date", "Today") ?: "Today"
                val dateText = widgetData.getString("compact_date", "Today") ?: "Today"
                val count = widgetData.getInt("widget_count", 0)
                val countText = widgetData.getString("widget_count_text", "$count schedules") ?: "$count schedules"
                val emptyText = widgetData.getString("widget_empty_text", "No schedules today!") ?: "No schedules today!"
                val itemsJson = widgetData.getString("compact_items_json", "[]") ?: "[]"

                setTextViewText(R.id.tv_compact_date, dateText)
                setTextViewText(R.id.tv_compact_badge, countText)

                val accentColor = Color.parseColor(if (isDark) "#B39DDB" else "#8B62D6")
                val jsonArray = JSONArray(itemsJson)
                if (jsonArray.length() == 0) {
                    setTextViewText(R.id.tv_compact_next, emptyText)
                } else {
                    val lines = mutableListOf<String>()
                    for (i in 0 until jsonArray.length()) {
//                        val item = jsonArray.getString(i)
//                        // '+'로 시작하는 줄에는 앞에 불릿(•)을 붙이지 않음
//                        lines.add(if (item.trim().startsWith("+")) item else "• $item")
                        lines.add(jsonArray.getString(i))
                    }
                    val formatted = WidgetStyleHelper.colorizeWidgetLines(lines.joinToString("\n"), accentColor, isDark)
                    setTextViewText(R.id.tv_compact_next, formatted)
                }

                val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.compact_widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}