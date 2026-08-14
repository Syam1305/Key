package com.aismartkeyboard.pro.ime

import android.content.Context
import android.util.TypedValue
import android.widget.FrameLayout

object KeyboardWindowController {

    private const val DEFAULT_HEIGHT_DP = 310f

    fun createInputViewContainer(context: Context): FrameLayout {
        return KeyboardHeightFrameLayout(
            context,
            standardHeightPx(context)
        )
    }

    fun standardHeightPx(context: Context): Int {
        return TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            DEFAULT_HEIGHT_DP,
            context.resources.displayMetrics
        ).toInt()
    }

    /**
     * InputMethodService installs the returned input view with its own layout
     * params. Reporting the desired measured height here lets its normal
     * non-fullscreen WRAP_CONTENT window use the keyboard's actual height.
     */
    private class KeyboardHeightFrameLayout(
        context: Context,
        private val keyboardHeightPx: Int,
    ) : FrameLayout(context) {
        override fun onMeasure(
            widthMeasureSpec: Int,
            heightMeasureSpec: Int,
        ) {
            val width = MeasureSpec.getSize(widthMeasureSpec)
            val childWidthMeasureSpec = MeasureSpec.makeMeasureSpec(
                width,
                MeasureSpec.EXACTLY
            )
            val childHeightMeasureSpec = MeasureSpec.makeMeasureSpec(
                keyboardHeightPx,
                MeasureSpec.EXACTLY
            )

            for (index in 0 until childCount) {
                getChildAt(index).measure(
                    childWidthMeasureSpec,
                    childHeightMeasureSpec
                )
            }

            setMeasuredDimension(width, keyboardHeightPx)
        }
    }
}