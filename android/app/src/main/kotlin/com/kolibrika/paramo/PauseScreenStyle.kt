package com.kolibrika.paramo

import android.animation.ValueAnimator
import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.graphics.drawable.GradientDrawable
import android.graphics.drawable.RippleDrawable
import android.os.Build
import android.util.TypedValue
import android.view.View
import android.view.WindowInsets
import android.view.animation.AccelerateDecelerateInterpolator

data class PausePalette(
    val background: Int,
    val centerGlow: Int,
    val foreground: Int,
    val foregroundMuted: Int,
    val primaryButtonBg: Int,
    val primaryButtonFg: Int,
    val secondaryButtonBg: Int,
    val secondaryButtonStroke: Int,
    val rippleColor: Int
)

object PauseScreenStyle {

    fun paletteFor(backgroundColor: Int): PausePalette {
        val r = Color.red(backgroundColor) / 255.0
        val g = Color.green(backgroundColor) / 255.0
        val b = Color.blue(backgroundColor) / 255.0
        val luminance = 0.299 * r + 0.587 * g + 0.114 * b
        val isLight = luminance > 0.52

        val foreground = if (isLight) 0xFF1A2420.toInt() else 0xFFECF2EE.toInt()
        val foregroundMuted = withAlpha(foreground, 0.64f)
        val centerGlow = blendColors(backgroundColor, foreground, if (isLight) 0.06f else 0.11f)
        val primaryButtonBg = if (isLight) 0xFF1D2A24.toInt() else 0xFFE8F0EB.toInt()
        val primaryButtonFg = if (isLight) 0xFFF3F6F3.toInt() else 0xFF1A2822.toInt()
        val secondaryButtonBg = withAlpha(foreground, 0.09f)
        val secondaryButtonStroke = withAlpha(foreground, 0.24f)
        val rippleColor = withAlpha(foreground, 0.18f)

        return PausePalette(
            background = backgroundColor,
            centerGlow = centerGlow,
            foreground = foreground,
            foregroundMuted = foregroundMuted,
            primaryButtonBg = primaryButtonBg,
            primaryButtonFg = primaryButtonFg,
            secondaryButtonBg = secondaryButtonBg,
            secondaryButtonStroke = secondaryButtonStroke,
            rippleColor = rippleColor
        )
    }

    fun radialBackground(palette: PausePalette, radiusPx: Float): GradientDrawable {
        return GradientDrawable(
            GradientDrawable.Orientation.TOP_BOTTOM,
            intArrayOf(palette.centerGlow, palette.background)
        ).apply {
            gradientType = GradientDrawable.RADIAL_GRADIENT
            setGradientCenter(0.5f, 0.34f)
            gradientRadius = radiusPx
        }
    }

    fun pillDrawable(
        fillColor: Int,
        rippleColor: Int,
        radiusPx: Float,
        strokeColor: Int? = null,
        strokeWidthPx: Int = 0
    ): Drawable {
        val shape = GradientDrawable().apply {
            shape = GradientDrawable.RECTANGLE
            cornerRadius = radiusPx
            setColor(fillColor)
            if (strokeColor != null && strokeWidthPx > 0) {
                setStroke(strokeWidthPx, strokeColor)
            }
        }
        return RippleDrawable(ColorStateList.valueOf(rippleColor), shape, null)
    }

    fun font(context: Context, weight: Int): Typeface {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val resId = when {
                weight >= 600 -> R.font.plus_jakarta_sans_semibold
                weight >= 500 -> R.font.plus_jakarta_sans_medium
                else -> R.font.plus_jakarta_sans_regular
            }
            return try {
                context.resources.getFont(resId)
            } catch (_: Exception) {
                fallbackTypeface(weight)
            }
        }
        return fallbackTypeface(weight)
    }

    private fun fallbackTypeface(weight: Int): Typeface {
        val style = if (weight >= 600) Typeface.BOLD else Typeface.NORMAL
        return Typeface.create("sans-serif", style)
    }

    fun applySystemBarPadding(
        view: View,
        horizontalDp: Float,
        topDp: Float,
        bottomDp: Float
    ) {
        val baseH = dp(view.context, horizontalDp)
        val baseTop = dp(view.context, topDp)
        val baseBottom = dp(view.context, bottomDp)
        view.setPadding(baseH, baseTop, baseH, baseBottom)

        view.setOnApplyWindowInsetsListener { v, insets ->
            val left: Int
            val top: Int
            val right: Int
            val bottom: Int
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val sys = insets.getInsets(
                    WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout()
                )
                left = sys.left
                top = sys.top
                right = sys.right
                bottom = sys.bottom
            } else {
                @Suppress("DEPRECATION")
                left = insets.systemWindowInsetLeft
                @Suppress("DEPRECATION")
                top = insets.systemWindowInsetTop
                @Suppress("DEPRECATION")
                right = insets.systemWindowInsetRight
                @Suppress("DEPRECATION")
                bottom = insets.systemWindowInsetBottom
            }
            v.setPadding(baseH + left, baseTop + top, baseH + right, baseBottom + bottom)
            insets
        }

        if (view.isAttachedToWindow) {
            view.requestApplyInsets()
        } else {
            view.addOnAttachStateChangeListener(object : View.OnAttachStateChangeListener {
                override fun onViewAttachedToWindow(v: View) {
                    v.removeOnAttachStateChangeListener(this)
                    v.requestApplyInsets()
                }

                override fun onViewDetachedFromWindow(v: View) {
                }
            })
        }
    }

    fun dp(context: Context, value: Float): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            value,
            context.resources.displayMetrics
        ).toInt()
    }

    fun withAlpha(color: Int, factor: Float): Int {
        val alpha = (255 * factor).toInt().coerceIn(0, 255)
        return Color.argb(alpha, Color.red(color), Color.green(color), Color.blue(color))
    }

    private fun blendColors(from: Int, to: Int, ratio: Float): Int {
        val inverse = 1f - ratio
        val r = (Color.red(from) * inverse + Color.red(to) * ratio).toInt()
        val g = (Color.green(from) * inverse + Color.green(to) * ratio).toInt()
        val b = (Color.blue(from) * inverse + Color.blue(to) * ratio).toInt()
        return Color.rgb(r, g, b)
    }
}

class BreathingHaloView(
    context: Context,
    private val foregroundColor: Int,
    private val showProgressArc: Boolean
) : View(context) {

    private var breathPhase = 0f
    private var progressFraction = 1f
    private var labelText = ""
    private var animator: ValueAnimator? = null

    private val outerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val innerPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    private val trackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = PauseScreenStyle.dp(context, 2.5f).toFloat()
        color = PauseScreenStyle.withAlpha(foregroundColor, 0.16f)
    }

    private val arcPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = PauseScreenStyle.dp(context, 2.5f).toFloat()
        strokeCap = Paint.Cap.ROUND
        color = PauseScreenStyle.withAlpha(foregroundColor, 0.85f)
    }

    private val textPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = foregroundColor
        textAlign = Paint.Align.CENTER
        typeface = PauseScreenStyle.font(context, 500)
        textSize = TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_SP,
            34f,
            context.resources.displayMetrics
        )
    }

    private val arcBounds = RectF()

    init {
        importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_YES
    }

    fun setLabel(text: String, textSizeSp: Float = 34f) {
        labelText = text
        contentDescription = text.ifEmpty { null }
        textPaint.textSize = TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_SP,
            textSizeSp,
            context.resources.displayMetrics
        )
        invalidate()
    }

    fun setProgress(fraction: Float) {
        progressFraction = fraction.coerceIn(0f, 1f)
        invalidate()
    }

    fun startBreathing() {
        if (animator?.isRunning == true) return
        animator = ValueAnimator.ofFloat(0f, 1f).apply {
            duration = 3200L
            repeatMode = ValueAnimator.REVERSE
            repeatCount = ValueAnimator.INFINITE
            interpolator = AccelerateDecelerateInterpolator()
            addUpdateListener {
                breathPhase = it.animatedValue as Float
                invalidate()
            }
            start()
        }
    }

    fun stopBreathing() {
        animator?.cancel()
        animator = null
    }

    override fun onDetachedFromWindow() {
        stopBreathing()
        super.onDetachedFromWindow()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val cx = width / 2f
        val cy = height / 2f
        val maxRadius = minOf(width, height) / 2f - PauseScreenStyle.dp(context, 6f)

        val outerRadius = maxRadius * (0.82f + 0.18f * breathPhase)
        outerPaint.color = PauseScreenStyle.withAlpha(foregroundColor, 0.08f + 0.08f * breathPhase)
        canvas.drawCircle(cx, cy, outerRadius, outerPaint)

        val innerRadius = maxRadius * (0.58f + 0.08f * breathPhase)
        innerPaint.color = PauseScreenStyle.withAlpha(foregroundColor, 0.14f + 0.07f * breathPhase)
        canvas.drawCircle(cx, cy, innerRadius, innerPaint)

        if (showProgressArc) {
            val arcRadius = maxRadius * 0.68f
            arcBounds.set(cx - arcRadius, cy - arcRadius, cx + arcRadius, cy + arcRadius)
            canvas.drawOval(arcBounds, trackPaint)
            canvas.drawArc(arcBounds, -90f, 360f * progressFraction, false, arcPaint)
        }

        if (labelText.isNotEmpty()) {
            val fm = textPaint.fontMetrics
            val textY = cy - (fm.ascent + fm.descent) / 2f
            canvas.drawText(labelText, cx, textY, textPaint)
        }
    }
}
