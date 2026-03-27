package com.freepay.app

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import androidx.core.app.ActivityCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * UssdMethodHandler
 *
 * Bridges Flutter ↔ Android for USSD payment operations.
 *
 * MethodChannel methods:
 *   - isAccessibilityEnabled      → Check if our service is enabled
 *   - openAccessibilitySettings   → Open Android accessibility settings
 *   - initiateUssdPayment         → Start the *99# payment flow
 *   - getSessionStatus            → Get current session status
 *   - cancelSession               → Cancel ongoing session
 *
 * EventChannel:
 *   - ussd_status_stream           → Real-time status updates pushed to Flutter
 */
class UssdMethodHandler(
    private val context: Context,
    private val flutterEngine: FlutterEngine
) {
    companion object {
        private const val METHOD_CHANNEL = "com.example.flowpay/ussd"
        private const val EVENT_CHANNEL = "com.example.flowpay/ussd_status"
        private const val TAG = "UssdMethodHandler"
    }

    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    /**
     * Register the method and event channels with the Flutter engine.
     */
    fun register() {
        // --- Method Channel ---
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            handleMethodCall(call, result)
        }

        // --- Event Channel (for real-time status updates) ---
        eventChannel = EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
        eventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
                // Register callback so the AccessibilityService can push updates
                UssdAccessibilityService.onStatusChanged = { status, message ->
                    mainHandler.post {
                        eventSink?.success(mapOf("status" to status, "message" to message))
                    }
                }
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
                UssdAccessibilityService.onStatusChanged = null
            }
        })

        Log.d(TAG, "Channels registered")
    }

    /**
     * Handle incoming method calls from Flutter.
     */
    private fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isAccessibilityEnabled" -> {
                result.success(isAccessibilityServiceEnabled())
            }

            "openAccessibilitySettings" -> {
                openAccessibilitySettings()
                result.success(true)
            }

            "initiateUssdPayment" -> {
                val upiId = call.argument<String>("upiId")
                val amount = call.argument<String>("amount")

                if (upiId.isNullOrBlank() || amount.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "upiId and amount are required", null)
                    return
                }

                if (!isAccessibilityServiceEnabled()) {
                    result.error("ACCESSIBILITY_DISABLED",
                        "FreePay Accessibility Service is not enabled. Please enable it in Settings.",
                        null)
                    return
                }

                initiateUssdPayment(upiId, amount, result)
            }

            "getSessionStatus" -> {
                result.success(mapOf(
                    "status" to UssdAccessibilityService.sessionStatus,
                    "message" to UssdAccessibilityService.lastResponse,
                    "step" to UssdAccessibilityService.currentStepLabel
                ))
            }

            "cancelSession" -> {
                UssdAccessibilityService.resetSession()
                result.success(true)
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    /**
     * Check if our UssdAccessibilityService is currently enabled in Android Settings.
     */
    private fun isAccessibilityServiceEnabled(): Boolean {
        val serviceName = "${context.packageName}/${UssdAccessibilityService::class.java.canonicalName}"
        val enabledServices = Settings.Secure.getString(
            context.contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        return enabledServices.split(':').any { it.equals(serviceName, ignoreCase = true) }
    }

    /**
     * Open the Android Accessibility Settings screen.
     */
    private fun openAccessibilitySettings() {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        context.startActivity(intent)
    }

    /**
     * Initiate the USSD *99# payment.
     *
     * Strategy:
     * 1. Start the automation session in the AccessibilityService
     * 2. Dial *99# using ACTION_CALL (requires CALL_PHONE permission)
     * 3. The AccessibilityService picks up the USSD dialog and automates the flow
     */
    private fun initiateUssdPayment(upiId: String, amount: String, result: MethodChannel.Result) {
        // Check CALL_PHONE permission
        if (ActivityCompat.checkSelfPermission(context, Manifest.permission.CALL_PHONE)
            != PackageManager.PERMISSION_GRANTED) {
            result.error("PERMISSION_DENIED", "CALL_PHONE permission not granted", null)
            return
        }

        try {
            // 1. Start the automation session
            UssdAccessibilityService.startSession(upiId, amount)

            // Push initial status to Flutter
            mainHandler.post {
                eventSink?.success(mapOf("status" to "in_progress", "message" to "Dialing *99#..."))
            }

            // 2. Dial *99# using ACTION_CALL
            val ussdCode = "*99${Uri.encode("#")}"
            val callIntent = Intent(Intent.ACTION_CALL)
            callIntent.data = Uri.parse("tel:$ussdCode")
            callIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            context.startActivity(callIntent)

            result.success(mapOf(
                "status" to "initiated",
                "message" to "USSD call initiated. Automation in progress..."
            ))

            Log.d(TAG, "USSD call initiated for UPI: $upiId, Amount: $amount")

        } catch (e: SecurityException) {
            Log.e(TAG, "Security exception", e)
            UssdAccessibilityService.resetSession()
            result.error("SECURITY_ERROR", "Cannot make USSD call: ${e.message}", null)
        } catch (e: Exception) {
            Log.e(TAG, "Error initiating USSD", e)
            UssdAccessibilityService.resetSession()
            result.error("ERROR", "Failed to initiate USSD: ${e.message}", null)
        }
    }

    /**
     * Cleanup when the Flutter engine is detached.
     */
    fun dispose() {
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        UssdAccessibilityService.onStatusChanged = null
        eventSink = null
    }
}
