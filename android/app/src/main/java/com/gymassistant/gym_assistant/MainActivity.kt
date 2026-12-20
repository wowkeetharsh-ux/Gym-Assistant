package com.gymassistant.gym_assistant

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.webkit.JavascriptInterface
import android.webkit.ValueCallback
import android.webkit.WebChromeClient
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import org.json.JSONObject

class MainActivity : Activity() {
    private lateinit var webView: WebView
    private var fileChooserCallback: ValueCallback<Array<Uri>>? = null
    private var filePickerLauncher = registerForActivityResultCompat()

    private fun registerForActivityResultCompat(): ActivityResultBridge = ActivityResultBridge(this) { result ->
        val callback = fileChooserCallback
        fileChooserCallback = null
        if (callback != null) {
            val data = result.data
            val uris = if (result.resultCode == Activity.RESULT_OK && data != null) {
                WebChromeClient.FileChooserParams.parseResult(result.resultCode, data)
            } else null
            callback.onReceiveValue(uris)
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = android.graphics.Color.rgb(7, 16, 29)
        window.navigationBarColor = android.graphics.Color.rgb(7, 16, 29)
        requestRuntimePermissions()

        webView = WebView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
            )
            settings.javaScriptEnabled = true
            settings.domStorageEnabled = true
            settings.databaseEnabled = true
            settings.allowFileAccess = true
            settings.allowContentAccess = true
            settings.allowFileAccessFromFileURLs = true
            settings.allowUniversalAccessFromFileURLs = false
            settings.mediaPlaybackRequiresUserGesture = false
            settings.javaScriptCanOpenWindowsAutomatically = false
            settings.setSupportMultipleWindows(false)
            settings.loadsImagesAutomatically = true
            settings.blockNetworkImage = false
            settings.mixedContentMode = android.webkit.WebSettings.MIXED_CONTENT_NEVER_ALLOW
            addJavascriptInterface(AlarmBridge(this@MainActivity), "NativeGymAssistant")
            webChromeClient = object : WebChromeClient() {
                override fun onShowFileChooser(
                    webView: WebView?,
                    filePathCallback: ValueCallback<Array<Uri>>?,
                    fileChooserParams: FileChooserParams?
                ): Boolean {
                    fileChooserCallback?.onReceiveValue(null)
                    fileChooserCallback = filePathCallback
                    return try {
                        val intent = fileChooserParams?.createIntent() ?: Intent(Intent.ACTION_GET_CONTENT).apply {
                            type = "*/*"
                            addCategory(Intent.CATEGORY_OPENABLE)
                        }
                        filePickerLauncher.launch(intent)
                        true
                    } catch (_: Exception) {
                        fileChooserCallback = null
                        false
                    }
                }
            }
            webViewClient = object : WebViewClient() {
                override fun shouldOverrideUrlLoading(view: WebView, request: WebResourceRequest): Boolean {
                    val uri = request.url
                    return uri.scheme != "file" && uri.scheme != "about" && uri.scheme != "data"
                }
                override fun onPageFinished(view: WebView, url: String) {
                    super.onPageFinished(view, url)
                    view.evaluateJavascript("window.gymAssistantNativePageReady && window.gymAssistantNativePageReady();", null)
                    val pending = AlarmScheduler.consumePendingAction(this@MainActivity)
                    if (pending.isNotBlank()) {
                        val js = "window.gymAssistantNativeAlarmAction && window.gymAssistantNativeAlarmAction(${JSONObject.quote(pending)});"
                        view.evaluateJavascript(js, null)
                    }
                    val activeId = AlarmScheduler.activeAlarmId(this@MainActivity)
                    if (activeId.isNotBlank()) {
                        view.evaluateJavascript("window.gymAssistantNativeAlarmStarted && window.gymAssistantNativeAlarmStarted(${JSONObject.quote(activeId)});", null)
                    }
                }
            }
        }
        setContentView(webView)
        webView.loadUrl("file:///android_asset/www/index.html")
    }

    private fun requestRuntimePermissions() {
        if (Build.VERSION.SDK_INT >= 33 && ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
        }
    }

    fun notifyAlarmStarted(id: String) {
        if (!::webView.isInitialized) return
        runOnUiThread {
            webView.evaluateJavascript("window.gymAssistantNativeAlarmStarted && window.gymAssistantNativeAlarmStarted(${JSONObject.quote(id)});", null)
        }
    }

    fun notifyAlarmAction(payload: String) {
        if (!::webView.isInitialized) return
        runOnUiThread {
            webView.evaluateJavascript("window.gymAssistantNativeAlarmAction && window.gymAssistantNativeAlarmAction(${JSONObject.quote(payload)});", null)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 1001) {
            AlarmBridge(this).requestExactAlarmPermission()
        }
    }

    @Deprecated("Deprecated in Android API")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == ActivityResultBridge.REQUEST_CODE) filePickerLauncher.dispatch(resultCode, data)
    }

    override fun onBackPressed() {
        if (::webView.isInitialized) {
            webView.evaluateJavascript("window.gymAssistantNativeBack && window.gymAssistantNativeBack();", null)
        } else {
            super.onBackPressed()
        }
    }

    override fun onDestroy() {
        fileChooserCallback?.onReceiveValue(null)
        fileChooserCallback = null
        if (::webView.isInitialized) {
            (webView.parent as? FrameLayout)?.removeView(webView)
            webView.destroy()
        }
        super.onDestroy()
    }

    companion object {
        @Volatile private var current: MainActivity? = null
        fun setCurrent(activity: MainActivity?) { current = activity }
        fun isActive(): Boolean = current != null
        fun sendAlarmStarted(id: String) { current?.notifyAlarmStarted(id) }
        fun sendAlarmAction(payload: String) { current?.notifyAlarmAction(payload) }
    }

    override fun onResume() { super.onResume(); setCurrent(this) }
    override fun onPause() { setCurrent(null); super.onPause() }
}
