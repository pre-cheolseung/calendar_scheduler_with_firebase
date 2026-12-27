package com.example.calendar_scheduler

import android.content.Context
import android.content.res.Configuration

object WidgetStyleHelper {
    private const val PREF_NAME = "HomeWidgetPreferences"
    private const val KEY_THEME = "widget_theme"
    private const val KEY_ALPHA = "widget_alpha"

    fun saveStyle(context: Context, theme: String, alpha: Int) {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putString(KEY_THEME, theme)
            .putInt(KEY_ALPHA, alpha)
            .apply()
    }

    fun getTheme(context: Context): String {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        return prefs.getString(KEY_THEME, "system") ?: "system"
    }

    fun getAlpha(context: Context): Int {
        val prefs = context.getSharedPreferences(PREF_NAME, Context.MODE_PRIVATE)
        return prefs.getInt(KEY_ALPHA, 255)
    }

    fun isDarkTheme(context: Context): Boolean {
        val theme = getTheme(context)
        if (theme == "dark") return true
        if (theme == "light") return false
        val nightMode = context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK
        return nightMode == Configuration.UI_MODE_NIGHT_YES
    }

    fun getDayHeaderColor(dayType: String?, isDark: Boolean): Int {
        return when (dayType) {
            "sunday" -> android.graphics.Color.parseColor(if (isDark) "#FF6B6B" else "#FF5252")
            "saturday" -> android.graphics.Color.parseColor(if (isDark) "#64B5F6" else "#448AFF")
            else -> android.graphics.Color.parseColor(if (isDark) "#B39DDB" else "#8B62D6")
        }
    }

    fun colorizeWidgetLines(
        text: String,
        accentColor: Int,
        isDark: Boolean
    ): android.text.SpannableStringBuilder {
        val sundayColor = android.graphics.Color.parseColor(if (isDark) "#FF6B6B" else "#FF5252")
        val saturdayColor = android.graphics.Color.parseColor(if (isDark) "#64B5F6" else "#448AFF")
        val builder = android.text.SpannableStringBuilder(text)

        var start = 0
        text.split("\n").forEach { line ->
            val end = start + line.length
            val trimmed = line.trim()
            if (trimmed.startsWith("+")) {
                builder.setSpan(
                    android.text.style.ForegroundColorSpan(accentColor),
                    start,
                    end,
                    android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
                )
            } else if (trimmed.startsWith("▸")) {
                val arrowIdx = line.indexOf("▸")
                val dateStart = start + arrowIdx + 1
                // '▸' 기호는 기본색
                builder.setSpan(
                    android.text.style.ForegroundColorSpan(accentColor),
                    start + arrowIdx,
                    dateStart,
                    android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
                )
                // 뒤의 날짜에만 주말 색상 적용
                val dayColor = when {
                    trimmed.contains("일 ") || trimmed.contains("Sun ") -> sundayColor
                    trimmed.contains("토 ") || trimmed.contains("Sat ") -> saturdayColor
                    else -> null
                }
                if (dayColor != null && dateStart < end) {
                    builder.setSpan(
                        android.text.style.ForegroundColorSpan(dayColor),
                        dateStart,
                        end,
                        android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
                    )
                }
            }
            start = end + 1
        }
        return builder
    }
}