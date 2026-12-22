package com.kolibrika.paramo

import android.app.Activity
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.CountDownTimer
import android.util.Log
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

class DelayActivity : Activity() {

    private var countDownTimer: CountDownTimer? = null
    private var hasNotifiedService = false
    private var delayStartMillis: Long = 0L
    private lateinit var haloView: BreathingHaloView
    private lateinit var hintTextView: TextView
    private lateinit var timeLimitContainer: LinearLayout
    private lateinit var timeLimitButtonsRow: LinearLayout
    private var targetPackageName: String? = null
    private var targetAppName: String? = null
    private var timeLimitOptions: List<Int> = emptyList()
    private var backInvokedCallback: OnBackInvokedCallback? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        registerBackHandler()

        delayStartMillis = System.currentTimeMillis()
        targetPackageName = intent.getStringExtra("packageName")
        targetAppName = intent.getStringExtra("appName")

        val hasAllExtras = intent.hasExtra("delaySeconds") &&
            intent.hasExtra("mindfulMessage") &&
            intent.hasExtra("backgroundColor") &&
            intent.hasExtra("timeLimitOptions")
        val fallbackConfig by lazy { MonitorConfig.load(this) }

        val delaySeconds = if (hasAllExtras) {
            intent.getIntExtra("delaySeconds", 5)
        } else {
            fallbackConfig.delaySeconds
        }
        val mindfulMessage = intent.getStringExtra("mindfulMessage")
            ?: fallbackConfig.mindfulMessage
        timeLimitOptions = intent.getIntArrayExtra("timeLimitOptions")?.toList()
            ?: fallbackConfig.timeLimitOptions
        val backgroundColor = if (intent.hasExtra("backgroundColor")) {
            intent.getIntExtra("backgroundColor", MonitorConfig.DEFAULT_BACKGROUND_COLOR)
        } else {
            fallbackConfig.backgroundColor
        }

        createLayout(mindfulMessage, backgroundColor, delaySeconds)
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
                getString(R.string.delay_before_opening, targetAppName)
            } else {
                getString(R.string.delay_take_a_breath)
            }
            textSize = 14f
            typeface = PauseScreenStyle.font(this@DelayActivity, 500)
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
                bottomMargin = PauseScreenStyle.dp(this@DelayActivity, 28f)
            }
            setLabel(delaySeconds.toString(), 36f)
        }
        rootLayout.addView(haloView)

        val messageTextView = TextView(this).apply {
            text = message
            textSize = 21f
            typeface = PauseScreenStyle.font(this@DelayActivity, 500)
            setLineSpacing(0f, 1.32f)
            setTextColor(palette.foreground)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@DelayActivity, 12f)
            }
        }
        rootLayout.addView(messageTextView)

        hintTextView = TextView(this).apply {
            text = getString(R.string.pause_take_slow_breath)
            textSize = 14f
            typeface = PauseScreenStyle.font(this@DelayActivity, 400)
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

        val stayButton = Button(this).apply {
            text = getString(R.string.delay_stay_mindful)
            isAllCaps = false
            textSize = 15.5f
            typeface = PauseScreenStyle.font(this@DelayActivity, 600)
            setTextColor(palette.primaryButtonFg)
            stateListAnimator = null
            background = PauseScreenStyle.pillDrawable(
                fillColor = palette.primaryButtonBg,
                rippleColor = palette.rippleColor,
                radiusPx = pillRadius
            )
            val vPad = PauseScreenStyle.dp(this@DelayActivity, 15f)
            setPadding(0, vPad, 0, vPad)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@DelayActivity, 14f)
            }
            setOnClickListener {
                countDownTimer?.cancel()
                goToHomeScreen()
            }
        }
        rootLayout.addView(stayButton)

        timeLimitContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            visibility = View.INVISIBLE
            alpha = 0f
        }

        val timeLimitLabel = TextView(this).apply {
            text = getString(R.string.delay_how_much_time)
            textSize = 13.5f
            typeface = PauseScreenStyle.font(this@DelayActivity, 500)
            setTextColor(palette.foregroundMuted)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@DelayActivity, 10f)
            }
        }
        timeLimitContainer.addView(timeLimitLabel)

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
                text = getString(R.string.time_option_minutes, minutes)
                isAllCaps = false
                textSize = 14f
                typeface = PauseScreenStyle.font(this@DelayActivity, 500)
                setTextColor(palette.foreground)
                stateListAnimator = null
                background = PauseScreenStyle.pillDrawable(
                    fillColor = palette.secondaryButtonBg,
                    rippleColor = palette.rippleColor,
                    radiusPx = pillRadius,
                    strokeColor = palette.secondaryButtonStroke,
                    strokeWidthPx = strokeWidth
                )
                val vPad = PauseScreenStyle.dp(this@DelayActivity, 13f)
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

        timeLimitContainer.addView(timeLimitButtonsRow)
        rootLayout.addView(timeLimitContainer)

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
        val totalMillis = seconds * 1000L

        countDownTimer = object : CountDownTimer(totalMillis, 50L) {
            override fun onTick(millisUntilFinished: Long) {
                val secondsRemaining = ((millisUntilFinished - 1) / 1000).toInt() + 1
                haloView.setLabel(secondsRemaining.toString(), 36f)
                haloView.setProgress(millisUntilFinished.toFloat() / totalMillis.toFloat())
            }

            override fun onFinish() {
                haloView.setLabel("0", 36f)
                haloView.setProgress(0f)
                hintTextView.text = getString(R.string.delay_choose_continue)

                timeLimitContainer.visibility = View.VISIBLE
                timeLimitContainer.animate().alpha(1f).setDuration(260L).start()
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
        Log.d("DelayActivity", "selectTimeLimit called: minutes=$minutes")
        countDownTimer?.cancel()
        notifyDelayScreenFinished(isContinue = true, timeLimitMinutes = minutes)
        finish()
    }

    private fun goToHomeScreen() {
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(homeIntent)
        notifyDelayScreenFinished(isContinue = false)
        finish()
    }

    override fun onStop() {
        super.onStop()
        countDownTimer?.cancel()
        haloView.stopBreathing()
        notifyDelayScreenFinished(isContinue = false)
        if (!isFinishing) {
            finish()
        }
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
        if (!hasNotifiedService) {
            val intent = Intent(AppMonitorService.ACTION_CLEAR_STUCK_STATE).setPackage(packageName)
            sendBroadcast(intent)
        }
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

    private fun notifyDelayScreenFinished(isContinue: Boolean = false, timeLimitMinutes: Int = 0) {
        if (hasNotifiedService) return
        hasNotifiedService = true

        val pauseDurationMs = if (delayStartMillis > 0L) {
            (System.currentTimeMillis() - delayStartMillis).coerceIn(0L, 120_000L)
        } else {
            0L
        }

        val service = AppMonitorService.getInstance()
        if (service != null) {
            service.onDelayScreenFinished(
                packageName = targetPackageName,
                appName = targetAppName,
                timeLimitMinutes = timeLimitMinutes,
                isStayingMindful = !isContinue,
                pauseDurationMs = pauseDurationMs
            )
        } else {
            val intent = Intent(AppMonitorService.ACTION_CLEAR_STUCK_STATE).setPackage(packageName)
            sendBroadcast(intent)
        }
    }
}
