package com.kolibrika.paramo

import android.content.Context
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView

class SessionSwitchPill(private val context: Context) {

    private val windowManager = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager
    private val mainHandler = Handler(Looper.getMainLooper())
    private var currentRoot: View? = null
    private var lastShownMillis: Long = 0L

    private val dismissRunnable = Runnable {
        animateOutAndRemove()
    }

    companion object {
        private const val TAG = "SessionSwitchPill"
        private const val VISIBLE_DURATION_MS = 1800L
        private const val FADE_IN_MS = 200L
        private const val FADE_OUT_MS = 220L
        private const val COOLDOWN_MS = 3500L
    }

    fun show(remainingMillis: Long, backgroundColor: Int) {
        if (remainingMillis <= 0L) return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(context)) {
            return
        }

        val now = System.currentTimeMillis()
        if (now - lastShownMillis < COOLDOWN_MS) {
            return
        }
        lastShownMillis = now

        mainHandler.removeCallbacks(dismissRunnable)
        removeCurrentViewImmediate()

        val palette = PauseScreenStyle.paletteFor(backgroundColor)
        val remainingSeconds = ((remainingMillis + 999L) / 1000L).coerceAtLeast(1L)
        val minutes = remainingSeconds / 60L
        val seconds = (remainingSeconds % 60L).toString().padStart(2, '0')

        val container = FrameLayout(context)
        val pill = LinearLayout(context).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            val hPad = PauseScreenStyle.dp(context, 14f)
            val vPad = PauseScreenStyle.dp(context, 8f)
            setPadding(hPad, vPad, hPad, vPad)
            background = GradientDrawable().apply {
                shape = GradientDrawable.RECTANGLE
                cornerRadius = PauseScreenStyle.dp(context, 999f).toFloat()
                setColor(PauseScreenStyle.withAlpha(palette.background, 0.94f))
                setStroke(PauseScreenStyle.dp(context, 1f), palette.secondaryButtonStroke)
            }
            elevation = PauseScreenStyle.dp(context, 6f).toFloat()
            alpha = 0f
            translationY = -PauseScreenStyle.dp(context, 10f).toFloat()
        }

        val dotSize = PauseScreenStyle.dp(context, 6f)
        val dot = View(context).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(PauseScreenStyle.withAlpha(palette.foreground, 0.72f))
            }
            layoutParams = LinearLayout.LayoutParams(dotSize, dotSize).apply {
                marginEnd = PauseScreenStyle.dp(context, 8f)
            }
        }
        pill.addView(dot)

        val label = TextView(context).apply {
            text = context.getString(R.string.time_remaining_value, minutes, seconds)
            textSize = 13f
            typeface = PauseScreenStyle.font(context, 500)
            setTextColor(palette.foreground)
            maxLines = 1
        }
        pill.addView(label)

        val margin = PauseScreenStyle.dp(context, 8f)
        container.addView(
            pill,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            ).apply {
                setMargins(margin, margin, margin, margin)
            }
        )

        val overlayType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            overlayType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = statusBarHeightPx() + PauseScreenStyle.dp(context, 10f)
        }

        try {
            windowManager.addView(container, params)
            currentRoot = container
            pill.animate()
                .alpha(1f)
                .translationY(0f)
                .setDuration(FADE_IN_MS)
                .setInterpolator(DecelerateInterpolator())
                .start()
            mainHandler.postDelayed(dismissRunnable, VISIBLE_DURATION_MS)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to show switch pill: ${e.message}")
            currentRoot = null
        }
    }

    fun dismiss() {
        mainHandler.removeCallbacks(dismissRunnable)
        removeCurrentViewImmediate()
    }

    private fun animateOutAndRemove() {
        val root = currentRoot as? FrameLayout ?: return
        val pill = root.getChildAt(0)
        if (pill == null) {
            removeCurrentViewImmediate()
            return
        }
        pill.animate()
            .alpha(0f)
            .translationY(-PauseScreenStyle.dp(context, 8f).toFloat())
            .setDuration(FADE_OUT_MS)
            .withEndAction {
                if (currentRoot === root) {
                    removeCurrentViewImmediate()
                }
            }
            .start()
    }

    private fun removeCurrentViewImmediate() {
        val root = currentRoot ?: return
        currentRoot = null
        try {
            if (root is FrameLayout && root.childCount > 0) {
                root.getChildAt(0).animate().cancel()
            }
            windowManager.removeViewImmediate(root)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to remove switch pill: ${e.message}")
        }
    }

    private fun statusBarHeightPx(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val top = windowManager.currentWindowMetrics.windowInsets
                .getInsets(WindowInsets.Type.statusBars()).top
            if (top > 0) top else PauseScreenStyle.dp(context, 32f)
        } else {
            @Suppress("DiscouragedApi")
            val resId = context.resources.getIdentifier("status_bar_height", "dimen", "android")
            if (resId > 0) {
                context.resources.getDimensionPixelSize(resId)
            } else {
                PauseScreenStyle.dp(context, 32f)
            }
        }
    }
}
