package com.example.calendar_scheduler

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

class WeeklyScheduleWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val isDark = WidgetStyleHelper.isDarkTheme(context)
        val alpha = WidgetStyleHelper.getAlpha(context)
        val textColor = Color.parseColor(if (isDark) "#F3F0F7" else "#22222A")

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.weekly_schedule_widget).apply {
                setImageViewResource(
                    R.id.iv_weekly_bg,
                    if (isDark) R.drawable.widget_bg_dark else R.drawable.widget_bg_light
                )
                setInt(R.id.iv_weekly_bg, "setImageAlpha", alpha)

                setTextColor(R.id.tv_weekly_range, Color.parseColor(if (isDark) "#B39DDB" else "#8B62D6"))
                setTextColor(R.id.tv_weekly_count, Color.parseColor(if (isDark) "#A09AA8" else "#6B6475"))
                setTextColor(R.id.tv_weekly_left, textColor)
                setTextColor(R.id.tv_weekly_right, textColor)

                val rangeText = widgetData.getString("weekly_range", "This Week") ?: "This Week"
                val count = widgetData.getInt("weekly_count", 0)
                val countText = widgetData.getString("weekly_count_text", "$count schedules") ?: "$count schedules"
                val emptyLeftText = widgetData.getString("weekly_empty_left", "No schedules! (Sun-Wed)") ?: "No schedules! (Sun-Wed)"
                val emptyRightText = widgetData.getString("weekly_empty_right", "No schedules! (Thu-Sat)") ?: "No schedules! (Thu-Sat)"
                val leftJson = widgetData.getString("weekly_left_json", "[]") ?: "[]"
                val rightJson = widgetData.getString("weekly_right_json", "[]") ?: "[]"

                setTextViewText(R.id.tv_weekly_range, rangeText)
                setTextViewText(R.id.tv_weekly_count, countText)

                val accentColor = Color.parseColor(if (isDark) "#B39DDB" else "#8B62D6")
                val leftList = parseGroups(leftJson)
                val rightList = parseGroups(rightJson)

                setTextViewText(
                    R.id.tv_weekly_left,
                    if (leftList.isEmpty()) {
                        emptyLeftText
                    } else {
                        WidgetStyleHelper.colorizeWidgetLines(leftList.joinToString("\n\n"), accentColor, isDark)
                    }
                )
                setTextViewText(
                    R.id.tv_weekly_right,
                    if (rightList.isEmpty()) {
                        emptyRightText
                    } else {
                        WidgetStyleHelper.colorizeWidgetLines(rightList.joinToString("\n\n"), accentColor, isDark)
                    }
                )

                val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                setOnClickPendingIntent(R.id.weekly_widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun parseGroups(json: String): List<String> {
        val arr = JSONArray(json)
        val result = mutableListOf<String>()
        for (i in 0 until arr.length()) {
            result.add(arr.getString(i))
        }
        return result
    }
}