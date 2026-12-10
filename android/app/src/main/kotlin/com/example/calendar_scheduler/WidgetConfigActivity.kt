package com.example.calendar_scheduler

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Bundle
import android.widget.Button
import android.widget.RadioGroup
import android.widget.SeekBar
import android.widget.TextView

class WidgetConfigActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_widget_config)

        val widgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        val themeGroup = findViewById<RadioGroup>(R.id.rg_theme)
        val alphaSeekBar = findViewById<SeekBar>(R.id.sb_alpha)
        val alphaValueText = findViewById<TextView>(R.id.tv_alpha_value)

        // 저장된 투명도(0~255)를 퍼센트(0~100%)로 변환해 초깃값 세팅
        val savedPercent = ((WidgetStyleHelper.getAlpha(this) * 100) / 255).coerceIn(0, 100)
        alphaSeekBar.progress = savedPercent
        alphaValueText.text = "$savedPercent%"

        // 슬라이더를 움직일 때마다 실시간으로 퍼센트 글자 갱신
        alphaSeekBar.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
            override fun onProgressChanged(seekBar: SeekBar?, progress: Int, fromUser: Boolean) {
                alphaValueText.text = "$progress%"
            }
            override fun onStartTrackingTouch(seekBar: SeekBar?) {}
            override fun onStopTrackingTouch(seekBar: SeekBar?) {}
        })

        when (WidgetStyleHelper.getTheme(this)) {
            "light" -> themeGroup.check(R.id.rb_light)
            "dark" -> themeGroup.check(R.id.rb_dark)
            else -> themeGroup.check(R.id.rb_system)
        }

        findViewById<Button>(R.id.btn_apply).setOnClickListener {
            val theme = when (themeGroup.checkedRadioButtonId) {
                R.id.rb_light -> "light"
                R.id.rb_dark -> "dark"
                else -> "system"
            }
            val alpha = ((alphaSeekBar.progress * 255) / 100).coerceIn(0, 255)
            WidgetStyleHelper.saveStyle(this, theme, alpha)

            val manager = AppWidgetManager.getInstance(this)
            listOf(
                TodayScheduleWidgetProvider::class.java,
                CompactScheduleWidgetProvider::class.java,
                WeeklyScheduleWidgetProvider::class.java
            ).forEach { cls ->
                val ids = manager.getAppWidgetIds(ComponentName(this, cls))
                if (ids.isNotEmpty()) {
                    sendBroadcast(Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE).apply {
                        component = ComponentName(this@WidgetConfigActivity, cls)
                        putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                    })
                }
            }
            setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
            finish()
        }
    }
    override fun onStop() {
        super.onStop()
        if (!isFinishing) {
            finish()
        }
    }
}