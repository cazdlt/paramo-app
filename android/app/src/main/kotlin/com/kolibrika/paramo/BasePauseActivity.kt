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

abstract class BasePauseActivity : Activity() {

    protected var countDownTimer: CountDownTimer? = null
    protected lateinit var haloView: BreathingHaloView
    protected lateinit var hintTextView: TextView
    protected lateinit var optionsContainer: LinearLayout
    protected lateinit var timeLimitButtonsRow: LinearLayout
    protected var targetPackageName: String? = null
    protected var targetAppName: String? = null
    protected var timeLimitOptions: List<Int> = emptyList()
    protected var hasResolvedOutcome: Boolean = false
    private var hasHandledUnintentionalCleanup: Boolean = false
    private var backInvokedCallback: OnBackInvokedCallback? = null

    protected abstract fun resolveMessage(fallbackConfig: Lazy<MonitorConfig>): String
    protected abstract fun resolveContextLabel(): String
    protected abstract fun resolvePrimaryButtonText(): String
    protected abstract fun resolveOptionsLabel(): String
    protected abstract fun resolveOptionButtonText(minutes: Int): String
    protected abstract fun resolveFinishedHaloLabel(): String
    protected abstract fun resolveFinishedHaloLabelSizeSp(): Float
    protected abstract fun resolveFinishedHintText(): String
    protected abstract fun onIntentionalDismiss()
    protected abstract fun onTimeLimitSelected(minutes: Int)
    protected open fun onUnintentionalStop() {}

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        registerBackHandler()

        targetPackageName = intent.getStringExtra("packageName")
        targetAppName = intent.getStringExtra("appName")

        val fallbackConfig = lazy { MonitorConfig.load(this) }

        val delaySeconds = if (intent.hasExtra("delaySeconds")) {
            intent.getIntExtra("delaySeconds", 5)
        } else {
            fallbackConfig.value.delaySeconds
        }.coerceAtLeast(1)

        val message = resolveMessage(fallbackConfig)
        timeLimitOptions = intent.getIntArrayExtra("timeLimitOptions")?.toList()
            ?: fallbackConfig.value.timeLimitOptions
        val backgroundColor = if (intent.hasExtra("backgroundColor")) {
            intent.getIntExtra("backgroundColor", MonitorConfig.DEFAULT_BACKGROUND_COLOR)
        } else {
            fallbackConfig.value.backgroundColor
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
            text = resolveContextLabel()
            textSize = 14f
            typeface = PauseScreenStyle.font(this@BasePauseActivity, 500)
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
                bottomMargin = PauseScreenStyle.dp(this@BasePauseActivity, 28f)
            }
            setLabel(delaySeconds.toString(), 36f)
        }
        rootLayout.addView(haloView)

        val messageTextView = TextView(this).apply {
            text = message
            textSize = 21f
            typeface = PauseScreenStyle.font(this@BasePauseActivity, 500)
            setLineSpacing(0f, 1.32f)
            setTextColor(palette.foreground)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@BasePauseActivity, 12f)
            }
        }
        rootLayout.addView(messageTextView)

        hintTextView = TextView(this).apply {
            text = getString(R.string.pause_take_slow_breath)
            textSize = 14f
            typeface = PauseScreenStyle.font(this@BasePauseActivity, 400)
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

        val primaryButton = Button(this).apply {
            text = resolvePrimaryButtonText()
            isAllCaps = false
            textSize = 15.5f
            typeface = PauseScreenStyle.font(this@BasePauseActivity, 600)
            setTextColor(palette.primaryButtonFg)
            stateListAnimator = null
            background = PauseScreenStyle.pillDrawable(
                fillColor = palette.primaryButtonBg,
                rippleColor = palette.rippleColor,
                radiusPx = pillRadius
            )
            val vPad = PauseScreenStyle.dp(this@BasePauseActivity, 15f)
            setPadding(0, vPad, 0, vPad)
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@BasePauseActivity, 14f)
            }
            setOnClickListener {
                dismissToHome()
            }
        }
        rootLayout.addView(primaryButton)

        optionsContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            )
            visibility = View.INVISIBLE
            alpha = 0f
        }

        val optionsLabel = TextView(this).apply {
            text = resolveOptionsLabel()
            textSize = 13.5f
            typeface = PauseScreenStyle.font(this@BasePauseActivity, 500)
            setTextColor(palette.foregroundMuted)
            gravity = Gravity.CENTER
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                bottomMargin = PauseScreenStyle.dp(this@BasePauseActivity, 10f)
            }
        }
        optionsContainer.addView(optionsLabel)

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
                text = resolveOptionButtonText(minutes)
                isAllCaps = false
                textSize = 14f
                typeface = PauseScreenStyle.font(this@BasePauseActivity, 500)
                setTextColor(palette.foreground)
                stateListAnimator = null
                background = PauseScreenStyle.pillDrawable(
                    fillColor = palette.secondaryButtonBg,
                    rippleColor = palette.rippleColor,
                    radiusPx = pillRadius,
                    strokeColor = palette.secondaryButtonStroke,
                    strokeWidthPx = strokeWidth
                )
                val vPad = PauseScreenStyle.dp(this@BasePauseActivity, 13f)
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

        optionsContainer.addView(timeLimitButtonsRow)
        rootLayout.addView(optionsContainer)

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
                haloView.setLabel(resolveFinishedHaloLabel(), resolveFinishedHaloLabelSizeSp())
                haloView.setProgress(0f)
                hintTextView.text = resolveFinishedHintText()

                optionsContainer.visibility = View.VISIBLE
                optionsContainer.animate().alpha(1f).setDuration(260L).start()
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
        if (hasResolvedOutcome) return
        hasResolvedOutcome = true
        countDownTimer?.cancel()
        haloView.stopBreathing()
        onTimeLimitSelected(minutes)
        finish()
    }

    protected fun dismissToHome() {
        if (hasResolvedOutcome) return
        hasResolvedOutcome = true
        countDownTimer?.cancel()
        haloView.stopBreathing()
        onIntentionalDismiss()
        goToHomeScreen()
        finish()
    }

    private fun goToHomeScreen() {
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(homeIntent)
    }

    override fun onStop() {
        super.onStop()
        countDownTimer?.cancel()
        haloView.stopBreathing()
        handleUnintentionalCleanupIfNeeded()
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
        handleUnintentionalCleanupIfNeeded()
    }

    private fun handleUnintentionalCleanupIfNeeded() {
        if (!hasResolvedOutcome && !hasHandledUnintentionalCleanup) {
            hasHandledUnintentionalCleanup = true
            onUnintentionalStop()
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
        dismissToHome()
    }

    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {
        handleBackNavigation()
    }
}
