package com.aismartkeyboard.pro.ime

import android.content.Context
import android.util.TypedValue
import android.view.View
import android.view.ViewGroup

/**
 * Keeps view-sizing math out of [AiKeyboardService] itself. A real keyboard
 * needs a predictable, density-independent height; this is intentionally
 * simple for Phase 4's basic layout and gets per-device/per-orientation
 * tuning in Phase 5.
 */
object KeyboardWindowController {

    private const val DEFAULT_HEIGHT_DP = 260f

    fun applyStandardHeight(context: Context, view: View) {
        val heightPx = TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP,
            DEFAULT_HEIGHT_DP,
            context.resources.displayMetrics
        ).toInt()

        view.layoutParams = ViewGroup.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT,
            heightPx
        )
    }
}