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

    fun colorizeMoreLines(text: String, accentColor: Int): android.text.SpannableStringBuilder {
        val builder = android.text.SpannableStringBuilder(text)
        var start = 0
        text.split("\n").forEach { line ->
            val end = start + line.length
            if (line.trim().startsWith("+")) {
                builder.setSpan(
                    android.text.style.ForegroundColorSpan(accentColor),
                    start,
                    end,
                    android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE
                )
            }
            start = end + 1
        }
        return builder
    }
}