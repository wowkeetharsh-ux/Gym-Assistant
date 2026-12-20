package com.gymassistant.gym_assistant

import android.app.Activity
import android.content.Intent

/** Small compatibility wrapper that keeps the WebChromeClient file chooser callback typed. */
class ActivityResultBridge(
    private val activity: Activity,
    private val onResult: (ActivityResultBridge.Result) -> Unit
) {
    data class Result(val resultCode: Int, val data: Intent?)
    fun launch(intent: Intent) {
        @Suppress("DEPRECATION")
        activity.startActivityForResult(intent, REQUEST_CODE)
    }
    fun dispatch(resultCode: Int, data: Intent?) = onResult(Result(resultCode, data))
    companion object { const val REQUEST_CODE = 7402 }
}
