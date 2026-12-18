package com.kolibrika.extra_mind_time

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.Space
import android.widget.TextView

class TimeExpiredActivity : Activity() {

    private lateinit var haloView: BreathingHaloView
    private var hasRecordedOutcome = false
    private var targetPackageName: String? = null
    private var targetAppName: String? = null
    private var timeLimitOptions: List<Int> = emptyList()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        @Suppress("DEPRECATION")
        window.addFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        window.addFlags(WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD)
        window.addFlags(WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED)
        window.addFlags(WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON)

        targetPackageName = intent.getStringExtra("packageName")
        targetAppName = intent.getStringExtra("appName")

        val fallbackConfig by lazy { MonitorConfig.load(this) }
        val message = intent.getStringExtra("message") ?: fallbackConfig.timeExpiredMessage
        timeLimitOptions = intent.getIntArrayExtra("timeLimitOptions")?.toList()
            ?: fallbackConfig.timeLimitOptions
        val backgroundColor = if (intent.hasExtra("backgroundColor")) {
            intent.getIntExtra("backgroundColor", MonitorConfig.DEFAULT_BACKGROUND_COLOR)
        } else {
            fallbackConfig.backgroundColor
        }

        createLayout(message, backgroundColor)
    }

    private fun createLayout(message: String, backgroundColor: Int) {
        val palette = PauseScreenStyle.paletteFor(backgroundColor)
        val screenHeight = resources.displayMetrics.heightPixels.toFloat()
        val bgDrawable = PauseScreenStyle.radialBackground(palette, screenHeight * 0.72f)
        val pillRadius = PauseScreenStyle.dp(this, 999f).toFloat()

        window.decorView.setBackgroundColor(palette.background)

        val rootLayout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.MATCH_PARENT
            )
            background = bgDrawable
            gravity = Gravity.CENTER_HORIZONTAL
        }
        PauseScreenStyle.applySystemBarPadding(
            rootLayout,
            horizontalDp = 28f,
            topDp = 24f,
            bottomDp = 44f
        )

        val contextLabel = TextView(this).apply {
            text = if (!targetAppName.isNullOrBlank()) {
                "Session on $targetAppName"
            } else {
                "Time complete"
            }
            textSize = 14f
            typeface = PauseScreenStyle.font(this@TimeExpiredActivity, 500)
            setTextColor(palette.foregroundMuted)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }
        rootLayout.addView(contextLabel)

        rootLayout.addView(Space(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 0, 0.9f)
        })

        val haloSize = PauseScreenStyle.dp(this, 124f)
        haloView = BreathingHaloView(this, palette.foreground, showProgressArc = false).apply {
            layoutParams = LinearLayout.LayoutParams(haloSize, haloSize).apply {
                bottomMargin = PauseScreenStyle.dp(this@TimeExpiredActivity, 28f)
            }
            setLabel("0:00", 22f)
        }
        rootLayout.addView(haloView)

        val messageTextView = TextView(this).apply {
            text = message
            textSize = 21f
            typeface = PauseScreenStyle.font(this@TimeExpiredActivity, 500)
            setLineSpacing(0f, 1.32f)
            setTextColor(palette.foreground)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }
        rootLayout.addView(messageTextView)

        rootLayout.addView(Space(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 0, 0.85f)
        })

        val stopButton = Button(this).apply {
            text = "Close app"
            isAllCaps = false
            textSize = 15.5f
            typeface = PauseScreenStyle.font(this@TimeExpiredActivity, 600)
            setTextColor(palette.primaryButtonFg)
            stateListAnimator = null
            background = PauseScreenStyle.pillDrawable(
                fillColor = palette.primaryButtonBg,
                rippleColor = palette.rippleColor,
                radiusPx = pillRadius
            )
            val vPad = PauseScreenStyle.dp(this@TimeExpiredActivity, 15f)
            setPadding(0, vPad, 0, vPad)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@TimeExpiredActivity, 14f)
            }
            setOnClickListener {
                goToHomeScreen()
            }
        }
        rootLayout.addView(stopButton)

        val extendLabel = TextView(this).apply {
            text = "Or add a little more time"
            textSize = 13.5f
            typeface = PauseScreenStyle.font(this@TimeExpiredActivity, 500)
            setTextColor(palette.foregroundMuted)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@TimeExpiredActivity, 10f)
            }
        }
        rootLayout.addView(extendLabel)

        val timeLimitButtonsRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            gravity = Gravity.CENTER
        }

        val gap = PauseScreenStyle.dp(this, 8f)
        val strokeWidth = PauseScreenStyle.dp(this, 1f)
        for ((index, minutes) in timeLimitOptions.withIndex()) {
            val button = Button(this).apply {
                text = "+$minutes min"
                isAllCaps = false
                textSize = 14f
                typeface = PauseScreenStyle.font(this@TimeExpiredActivity, 500)
                setTextColor(palette.foreground)
                stateListAnimator = null
                background = PauseScreenStyle.pillDrawable(
                    fillColor = palette.secondaryButtonBg,
                    rippleColor = palette.rippleColor,
                    radiusPx = pillRadius,
                    strokeColor = palette.secondaryButtonStroke,
                    strokeWidthPx = strokeWidth
                )
                val vPad = PauseScreenStyle.dp(this@TimeExpiredActivity, 13f)
                setPadding(0, vPad, 0, vPad)
                layoutParams = LinearLayout.LayoutParams(
                    0,
                    LinearLayout.LayoutParams.WRAP_CONTENT,
                    1f
                ).apply {
                    if (index > 0) marginStart = gap
                }
                setOnClickListener {
                    selectTimeLimit(minutes)
                }
            }
            timeLimitButtonsRow.addView(button)
        }

        rootLayout.addView(timeLimitButtonsRow)

        setContentView(rootLayout)
        haloView.startBreathing()
    }

    private fun selectTimeLimit(minutes: Int) {
        hasRecordedOutcome = true
        haloView.stopBreathing()
        AppMonitorService.getInstance()?.onTimeLimitExtended(targetPackageName, targetAppName, minutes)
        finish()
    }

    private fun goToHomeScreen() {
        recordClosedIfNeeded()
        haloView.stopBreathing()
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(homeIntent)
        finish()
    }

    override fun onStop() {
        super.onStop()
        recordClosedIfNeeded()
        haloView.stopBreathing()
        if (!isFinishing) {
            finish()
        }
    }

    private fun recordClosedIfNeeded() {
        if (hasRecordedOutcome) return
        hasRecordedOutcome = true
        AppMonitorService.getInstance()?.onTimeExpiredClosed(targetPackageName, targetAppName)
    }

    override fun onDestroy() {
        super.onDestroy()
        haloView.stopBreathing()
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
    }
}
