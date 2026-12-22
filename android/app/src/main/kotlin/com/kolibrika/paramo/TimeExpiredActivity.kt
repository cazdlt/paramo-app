package com.kolibrika.paramo

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.CountDownTimer
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.view.WindowInsetsController
import android.view.WindowManager
import android.window.OnBackInvokedCallback
import android.window.OnBackInvokedDispatcher
import android.widget.Button
import android.widget.LinearLayout
import android.widget.Space
import android.widget.TextView

class TimeExpiredActivity : Activity() {

    private var countDownTimer: CountDownTimer? = null
    private lateinit var haloView: BreathingHaloView
    private lateinit var hintTextView: TextView
    private lateinit var extendContainer: LinearLayout
    private lateinit var timeLimitButtonsRow: LinearLayout
    private var hasRecordedOutcome = false
    private var targetPackageName: String? = null
    private var targetAppName: String? = null
    private var timeLimitOptions: List<Int> = emptyList()
    private var backInvokedCallback: OnBackInvokedCallback? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        registerBackHandler()

        targetPackageName = intent.getStringExtra("packageName")
        targetAppName = intent.getStringExtra("appName")

        val fallbackConfig by lazy { MonitorConfig.load(this) }
        val delaySeconds = if (intent.hasExtra("delaySeconds")) {
            intent.getIntExtra("delaySeconds", 5)
        } else {
            fallbackConfig.delaySeconds
        }
        val message = intent.getStringExtra("message") ?: fallbackConfig.timeExpiredMessage
        timeLimitOptions = intent.getIntArrayExtra("timeLimitOptions")?.toList()
            ?: fallbackConfig.timeLimitOptions
        val backgroundColor = if (intent.hasExtra("backgroundColor")) {
            intent.getIntExtra("backgroundColor", MonitorConfig.DEFAULT_BACKGROUND_COLOR)
        } else {
            fallbackConfig.backgroundColor
        }

        createLayout(message, backgroundColor, delaySeconds)
        startCountdown(delaySeconds)
    }

    private fun createLayout(message: String, backgroundColor: Int, delaySeconds: Int) {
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
                getString(R.string.expired_session_on, targetAppName)
            } else {
                getString(R.string.expired_time_complete)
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

        val haloSize = PauseScreenStyle.dp(this, 144f)
        haloView = BreathingHaloView(this, palette.foreground, showProgressArc = true).apply {
            layoutParams = LinearLayout.LayoutParams(haloSize, haloSize).apply {
                bottomMargin = PauseScreenStyle.dp(this@TimeExpiredActivity, 28f)
            }
            setLabel(delaySeconds.toString(), 36f)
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
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@TimeExpiredActivity, 12f)
            }
        }
        rootLayout.addView(messageTextView)

        hintTextView = TextView(this).apply {
            text = getString(R.string.pause_take_slow_breath)
            textSize = 14f
            typeface = PauseScreenStyle.font(this@TimeExpiredActivity, 400)
            setTextColor(palette.foregroundMuted)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
        }
        rootLayout.addView(hintTextView)

        rootLayout.addView(Space(this).apply {
            layoutParams = LinearLayout.LayoutParams(0, 0, 0.85f)
        })

        val stopButton = Button(this).apply {
            text = getString(R.string.expired_close_app)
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
                countDownTimer?.cancel()
                goToHomeScreen()
            }
        }
        rootLayout.addView(stopButton)

        extendContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            visibility = View.INVISIBLE
            alpha = 0f
        }

        val extendLabel = TextView(this).apply {
            text = getString(R.string.expired_add_more_time)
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
        extendContainer.addView(extendLabel)

        timeLimitButtonsRow = LinearLayout(this).apply {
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
                text = getString(R.string.time_option_extend_minutes, minutes)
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
                isEnabled = false
                setOnClickListener {
                    selectTimeLimit(minutes)
                }
            }
            timeLimitButtonsRow.addView(button)
        }

        extendContainer.addView(timeLimitButtonsRow)
        rootLayout.addView(extendContainer)

        setContentView(rootLayout)
        hideSystemBars()
        haloView.startBreathing()
    }

    private fun hideSystemBars() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.insetsController?.let { controller ->
                controller.hide(WindowInsets.Type.statusBars())
                controller.systemBarsBehavior =
                    WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
            }
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN)
        }
    }

    private fun startCountdown(seconds: Int) {
        val totalMillis = seconds.coerceAtLeast(1) * 1000L

        countDownTimer = object : CountDownTimer(totalMillis, 50L) {
            override fun onTick(millisUntilFinished: Long) {
                val secondsRemaining = ((millisUntilFinished - 1) / 1000).toInt() + 1
                haloView.setLabel(secondsRemaining.toString(), 36f)
                haloView.setProgress(millisUntilFinished.toFloat() / totalMillis.toFloat())
            }

            override fun onFinish() {
                haloView.setLabel("0:00", 22f)
                haloView.setProgress(0f)
                hintTextView.text = getString(R.string.expired_choose_action)

                extendContainer.visibility = View.VISIBLE
                extendContainer.animate().alpha(1f).setDuration(260L).start()
                for (i in 0 until timeLimitButtonsRow.childCount) {
                    val child = timeLimitButtonsRow.getChildAt(i)
                    if (child is Button) {
                        child.isEnabled = true
                    }
                }
            }
        }.start()
    }

    private fun selectTimeLimit(minutes: Int) {
        countDownTimer?.cancel()
        hasRecordedOutcome = true
        haloView.stopBreathing()
        AppMonitorService.getInstance()?.onTimeLimitExtended(targetPackageName, targetAppName, minutes)
        finish()
    }

    private fun goToHomeScreen() {
        countDownTimer?.cancel()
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
        countDownTimer?.cancel()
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
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            backInvokedCallback?.let {
                onBackInvokedDispatcher.unregisterOnBackInvokedCallback(it)
            }
            backInvokedCallback = null
        }
        countDownTimer?.cancel()
        haloView.stopBreathing()
    }

    private fun registerBackHandler() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val callback = OnBackInvokedCallback {
                handleBackNavigation()
            }
            onBackInvokedDispatcher.registerOnBackInvokedCallback(
                OnBackInvokedDispatcher.PRIORITY_DEFAULT,
                callback
            )
            backInvokedCallback = callback
        }
    }

    private fun handleBackNavigation() {
        if (isFinishing) return
        countDownTimer?.cancel()
        goToHomeScreen()
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        handleBackNavigation()
    }
}
