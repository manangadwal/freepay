package com.freepay.app

import android.accessibilityservice.AccessibilityService
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.util.Log
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * UssdAccessibilityService
 *
 * Monitors USSD dialog windows (from com.android.phone) and automatically
 * interacts with them to complete the *99# payment flow.
 *
 * CONTENT-BASED DETECTION — works across all banks:
 *   - Welcome screen        → click OK/dismiss
 *   - Main menu (Send Money) → send "1"
 *   - Payment mode menu      → find & send UPI ID option
 *   - Enter UPI ID prompt    → send the target UPI ID
 *   - Enter Amount prompt    → send the target amount
 *   - Remark prompt          → send "1" to skip
 *   - MPIN/PIN prompt        → STOP (user enters manually)
 *   - Success/Failure        → report to Flutter
 */
class UssdAccessibilityService : AccessibilityService() {

    companion object {
        private const val TAG = "USSD_FLOW"

        // --- Payment session data (set by Flutter before initiating USSD) ---
        @Volatile var targetUpiId: String? = null
        @Volatile var targetAmount: String? = null

        // --- Session state ---
        @Volatile var isSessionActive: Boolean = false
        @Volatile var waitingForMpin: Boolean = false
        @Volatile var lastResponse: String = ""
        @Volatile var lastProcessedText: String = ""
        @Volatile var sessionStatus: String = "idle"
        @Volatile var currentStepLabel: String = ""

        // --- Callback to notify Flutter of state changes ---
        var onStatusChanged: ((String, String) -> Unit)? = null

        // Track what we've already done to avoid re-sending
        @Volatile var sentSendMoney: Boolean = false
        @Volatile var sentUpiOption: Boolean = false
        @Volatile var sentUpiId: Boolean = false
        @Volatile var sentAmount: Boolean = false
        @Volatile var sentRemark: Boolean = false

        fun startSession(upiId: String, amount: String) {
            targetUpiId = upiId
            targetAmount = amount
            isSessionActive = true
            waitingForMpin = false
            sessionStatus = "in_progress"
            lastResponse = ""
            lastProcessedText = ""
            currentStepLabel = ""
            sentSendMoney = false
            sentUpiOption = false
            sentUpiId = false
            sentAmount = false
            sentRemark = false
            Log.d(TAG, "═══════════════════════════════════════════")
            Log.d(TAG, "  SESSION STARTED")
            Log.d(TAG, "  UPI ID: $upiId")
            Log.d(TAG, "  Amount: $amount")
            Log.d(TAG, "═══════════════════════════════════════════")
            notifyFlutter("in_progress", "Dialing *99#...")
        }

        fun resetSession() {
            Log.d(TAG, "═══════════════════════════════════════════")
            Log.d(TAG, "  SESSION RESET")
            Log.d(TAG, "═══════════════════════════════════════════")
            targetUpiId = null
            targetAmount = null
            isSessionActive = false
            waitingForMpin = false
            sessionStatus = "idle"
            lastResponse = ""
            lastProcessedText = ""
            currentStepLabel = ""
            sentSendMoney = false
            sentUpiOption = false
            sentUpiId = false
            sentAmount = false
            sentRemark = false
        }

        private fun notifyFlutter(status: String, message: String) {
            sessionStatus = status
            lastResponse = message
            Log.d(TAG, "  → Flutter notification: status=$status, message=$message")
            onStatusChanged?.invoke(status, message)
        }
    }

    private val handler = Handler(Looper.getMainLooper())

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "✓ Accessibility Service connected")
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || !isSessionActive) return

        val packageName = event.packageName?.toString() ?: return
        if (!packageName.contains("phone") && !packageName.contains("dialer") && !packageName.contains("telecom")) {
            return
        }

        when (event.eventType) {
            AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED,
            AccessibilityEvent.TYPE_WINDOW_CONTENT_CHANGED -> {
                handleUssdDialog(event)
            }
        }
    }

    private fun handleUssdDialog(event: AccessibilityEvent) {
        val rootNode = rootInActiveWindow ?: return

        try {
            val dialogText = extractUssdDialogText(rootNode)
            if (dialogText.isNullOrBlank()) return

            // Avoid re-processing the exact same dialog text
            if (dialogText == lastProcessedText) return

            Log.d(TAG, "───────────────────────────────────────────")
            Log.d(TAG, "  NEW USSD SCREEN DETECTED")
            Log.d(TAG, "───────────────────────────────────────────")
            Log.d(TAG, "  Dialog text:")
            dialogText.split("\n").forEach { line ->
                Log.d(TAG, "    | $line")
            }

            val lowerText = dialogText.lowercase()

            // Log what we've sent so far
            Log.d(TAG, "  State: sentSendMoney=$sentSendMoney, sentUpiOption=$sentUpiOption, sentUpiId=$sentUpiId, sentAmount=$sentAmount, sentRemark=$sentRemark")

            // Log the node tree for debugging
            Log.d(TAG, "  Node tree:")
            logNodeTree(rootNode, 2)

            // ── DETECTION ORDER MATTERS! ──────────────────────────────
            // Menu items can contain words like "UPI PIN" which would
            // falsely trigger MPIN detection. So we check menus FIRST.

            // 1. SUCCESS / FAILURE — terminal states (check first)
            if (lowerText.contains("success") || lowerText.contains("approved") || lowerText.contains("completed")) {
                Log.d(TAG, "  ✓ MATCH: SUCCESS detected")
                lastProcessedText = dialogText
                notifyFlutter("completed", "Payment successful!")
                // Auto-dismiss the USSD dialog after a short delay
                handler.postDelayed({
                    val root = rootInActiveWindow ?: return@postDelayed
                    try { clickDismissButton(root) } finally { root.recycle() }
                }, 500)
                resetSession()
                return
            }
            if ((lowerText.contains("fail") || lowerText.contains("declined") || lowerText.contains("rejected")
                        || lowerText.contains("insufficient") || lowerText.contains("timeout") || lowerText.contains("timed out")
                        || lowerText.contains("invalid") || lowerText.contains("incorrect") || lowerText.contains("error")
                        || lowerText.contains("could not"))
                && !lowerText.contains("enter upi") && !lowerText.contains("enter a")
                && !lowerText.contains("1. send money") && !lowerText.contains("enter mobile")) {
                Log.d(TAG, "  ✗ MATCH: FAILURE detected")
                lastProcessedText = dialogText
                notifyFlutter("error", dialogText)
                handler.postDelayed({
                    val root = rootInActiveWindow ?: return@postDelayed
                    try { clickDismissButton(root) } finally { root.recycle() }
                }, 500)
                resetSession()
                return
            }

            // 2. WELCOME screen (no EditText, just a message)
            if (lowerText.contains("welcome")) {
                val hasEditText = findNodeByClassName(rootNode, "android.widget.EditText") != null
                if (!hasEditText) {
                    Log.d(TAG, "  ✓ MATCH: WELCOME screen (no EditText) — clicking OK")
                    lastProcessedText = dialogText
                    clickDismissButton(rootNode)
                    return
                }
            }

            // 3. MAIN MENU — has numbered options including "Send Money"
            //    (Must check BEFORE MPIN because menu has "7. UPI PIN")
            if (lowerText.contains("send money") && lowerText.contains("1.") && !sentSendMoney) {
                Log.d(TAG, "  ✓ MATCH: MAIN MENU — sending '1' for Send Money")
                lastProcessedText = dialogText
                sentSendMoney = true
                notifyFlutter("in_progress", "Selecting 'Send Money'...")
                currentStepLabel = "send_money"
                delayedInput(rootNode, "1")
                return
            }

            // 4. PAYMENT MODE sub-menu — "Send Money to:"
            if ((lowerText.contains("send money to") || lowerText.contains("payment mode"))
                && !sentUpiOption) {
                val isPhone = targetUpiId?.contains("@") == false
                val pickWords = if (isPhone) listOf("mobile", "phone", "number") else listOf("upi", "vpa", "virtual")
                val fallbackOption = if (isPhone) "1" else "3"
                val optionNum = findOptionNumber(dialogText, pickWords) ?: fallbackOption

                Log.d(TAG, "  ✓ MATCH: PAYMENT MODE MENU — sending '$optionNum'")
                lastProcessedText = dialogText
                sentUpiOption = true
                val msg = if (isPhone) "Selecting Mobile Number option..." else "Selecting UPI ID option..."
                notifyFlutter("in_progress", msg)
                currentStepLabel = "select_upi"
                delayedInput(rootNode, optionNum)
                return
            }

            // 5. ENTER UPI ID or MOBILE NO prompt
            if ((lowerText.contains("enter upi") || lowerText.contains("enter vpa")
                        || lowerText.contains("beneficiary upi") || lowerText.contains("payee upi")
                        || lowerText.contains("enter mobile") || lowerText.contains("mobile number")
                        || lowerText.contains("mobile no")
                        || (lowerText.contains("upi id") && !lowerText.contains("1. send")))
                && !sentUpiId) {
                val upiId = targetUpiId
                if (upiId == null) {
                    Log.e(TAG, "  ✗ ERROR: Target not set!")
                    notifyFlutter("error", "Target not set")
                    resetSession()
                    return
                }
                Log.d(TAG, "  ✓ MATCH: ENTER TARGET — sending '$upiId'")
                lastProcessedText = dialogText
                sentUpiId = true
                notifyFlutter("in_progress", "Entering details: $upiId")
                currentStepLabel = "enter_upi"
                delayedInput(rootNode, upiId)
                return
            }

            // 6. ENTER AMOUNT prompt
            if ((lowerText.contains("enter amount") || lowerText.contains("amount in rs")
                        || lowerText.contains("amount in ₹") || lowerText.contains("enter the amount"))
                && !sentAmount) {
                val amount = targetAmount
                if (amount == null) {
                    Log.e(TAG, "  ✗ ERROR: Amount not set!")
                    notifyFlutter("error", "Amount not set")
                    resetSession()
                    return
                }
                Log.d(TAG, "  ✓ MATCH: ENTER AMOUNT — sending '$amount'")
                lastProcessedText = dialogText
                sentAmount = true
                notifyFlutter("in_progress", "Entering amount: ₹$amount")
                currentStepLabel = "enter_amount"
                delayedInput(rootNode, amount)
                return
            }

            // 7. REMARK prompt — auto-skip
            if ((lowerText.contains("remark") || lowerText.contains("comment"))
                && !sentRemark
                && !lowerText.contains("1. send money")) {
                Log.d(TAG, "  ✓ MATCH: REMARK — sending '1' to skip")
                lastProcessedText = dialogText
                sentRemark = true
                notifyFlutter("in_progress", "Skipping remark...")
                currentStepLabel = "skip_remark"
                delayedInput(rootNode, "1")
                return
            }

            // 8. MPIN / PIN prompt — STOP automation (checked LAST for menus)
            //    Only match if this is clearly asking to ENTER pin, not a menu listing "UPI PIN"
            val isMpinPrompt = (lowerText.contains("enter") && lowerText.contains("mpin"))
                || (lowerText.contains("enter") && lowerText.contains("upi pin"))
                || (lowerText.contains("enter") && lowerText.contains("pin") && !lowerText.contains("1. send"))
                || (lowerText.contains("mpin") && !lowerText.contains("1. send") && !lowerText.contains("2. request"))
            if (isMpinPrompt && !waitingForMpin) {
                Log.d(TAG, "  ✓ MATCH: MPIN PROMPT — pausing automation, waiting for user")
                lastProcessedText = dialogText
                waitingForMpin = true
                notifyFlutter("waiting_mpin", "Enter your UPI MPIN in the USSD dialog on screen")
                // Keep isSessionActive = true so we detect success/failure after MPIN
                return
            }
            // If already waiting for MPIN and same screen, skip
            if (isMpinPrompt && waitingForMpin) return

            // 9. CONFIRMATION screen
            if (lowerText.contains("confirm") && (lowerText.contains("pay") || lowerText.contains("send"))) {
                if ((lowerText.contains("pin") || lowerText.contains("mpin")) && !waitingForMpin) {
                    Log.d(TAG, "  ✓ MATCH: CONFIRM + MPIN — pausing automation")
                    lastProcessedText = dialogText
                    waitingForMpin = true
                    notifyFlutter("waiting_mpin", "Enter your UPI MPIN in the USSD dialog on screen")
                    return
                }
                Log.d(TAG, "  ✓ MATCH: CONFIRMATION — sending '1'")
                lastProcessedText = dialogText
                notifyFlutter("in_progress", "Confirming payment...")
                delayedInput(rootNode, "1")
                return
            }

            // 10. UNRECOGNIZED TERMINAL SCREEN (No EditText means flow is dead)
            val hasEditText = findNodeByClassName(rootNode, "android.widget.EditText") != null
            if (!hasEditText) {
                Log.d(TAG, "  ✗ MATCH: Terminal info/error screen (No input field)")
                lastProcessedText = dialogText
                notifyFlutter("error", dialogText)
                handler.postDelayed({
                    val root = rootInActiveWindow ?: return@postDelayed
                    try { clickDismissButton(root) } finally { root.recycle() }
                }, 500)
                resetSession()
                return
            }

            // Unrecognized
            Log.d(TAG, "  ? UNRECOGNIZED SCREEN — not acting on it")
            Log.d(TAG, "───────────────────────────────────────────")

        } catch (e: Exception) {
            Log.e(TAG, "  ✗ EXCEPTION: ${e.message}", e)
            notifyFlutter("error", "Error: ${e.message}")
        } finally {
            rootNode.recycle()
        }
    }

    /**
     * Delayed input — waits 300ms for the dialog to fully render, then sets text + clicks Send.
     */
    private fun delayedInput(originalRoot: AccessibilityNodeInfo, response: String) {
        handler.postDelayed({
            val root = rootInActiveWindow
            if (root == null) {
                Log.e(TAG, "  ✗ delayedInput: rootInActiveWindow is null!")
                return@postDelayed
            }
            try {
                val success = inputUssdResponse(root, response)
                Log.d(TAG, "  → delayedInput('$response') result: $success")
            } finally {
                root.recycle()
            }
        }, 500)
    }

    // ── TEXT EXTRACTION ──────────────────────────────────────────

    private fun extractUssdDialogText(root: AccessibilityNodeInfo): String? {
        val textBuilder = StringBuilder()
        traverseForText(root, textBuilder)
        val text = textBuilder.toString().trim()
        return if (text.isNotEmpty()) text else null
    }

    private fun traverseForText(node: AccessibilityNodeInfo, builder: StringBuilder) {
        val nodeText = node.text?.toString()
        if (!nodeText.isNullOrBlank()) {
            val className = node.className?.toString() ?: ""
            // Skip button labels
            if (!className.contains("Button")) {
                if (builder.isNotEmpty()) builder.append("\n")
                builder.append(nodeText)
            }
        }
        for (i in 0 until node.childCount) {
            val child = node.getChild(i) ?: continue
            try { traverseForText(child, builder) } finally { child.recycle() }
        }
    }

    // ── OPTION NUMBER FINDER ────────────────────────────────────

    private fun findOptionNumber(dialogText: String, keywords: List<String>): String? {
        val lines = dialogText.split("\n")
        for (line in lines) {
            val lowerLine = line.lowercase().trim()
            if (keywords.any { lowerLine.contains(it) }) {
                val match = Regex("^\\s*(\\d+)").find(lowerLine)
                if (match != null) return match.groupValues[1]
            }
        }
        return null
    }

    // ── USSD INTERACTION ────────────────────────────────────────

    private fun inputUssdResponse(root: AccessibilityNodeInfo, response: String): Boolean {
        val editText = findNodeByClassName(root, "android.widget.EditText")
        if (editText != null) {
            try {
                val args = Bundle()
                args.putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE, response)
                val setResult = editText.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)
                Log.d(TAG, "  → setText('$response') result: $setResult")

                val sendButton = findSendButton(root)
                if (sendButton != null) {
                    try {
                        val clickResult = sendButton.performAction(AccessibilityNodeInfo.ACTION_CLICK)
                        Log.d(TAG, "  → clickSend result: $clickResult")
                        return clickResult
                    } finally {
                        sendButton.recycle()
                    }
                } else {
                    Log.e(TAG, "  ✗ No Send button found!")
                }
            } finally {
                editText.recycle()
            }
        } else {
            Log.e(TAG, "  ✗ No EditText found in dialog!")
        }
        return false
    }

    private fun clickDismissButton(root: AccessibilityNodeInfo) {
        val button = findNodeByText(root, listOf("ok", "cancel", "dismiss", "close"))
        if (button != null) {
            try {
                button.performAction(AccessibilityNodeInfo.ACTION_CLICK)
                Log.d(TAG, "  → clickDismiss: OK")
            } finally {
                button.recycle()
            }
        } else {
            Log.e(TAG, "  ✗ No dismiss button found!")
        }
    }

    // ── NODE HELPERS ────────────────────────────────────────────

    private fun findNodeByClassName(root: AccessibilityNodeInfo, className: String): AccessibilityNodeInfo? {
        if (root.className?.toString() == className) return AccessibilityNodeInfo.obtain(root)
        for (i in 0 until root.childCount) {
            val child = root.getChild(i) ?: continue
            try {
                val result = findNodeByClassName(child, className)
                if (result != null) return result
            } finally { child.recycle() }
        }
        return null
    }

    private fun findSendButton(root: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        return findNodeByText(root, listOf("send", "reply", "ok", "submit", "next"))
    }

    private fun findNodeByText(root: AccessibilityNodeInfo, keywords: List<String>): AccessibilityNodeInfo? {
        val nodeText = root.text?.toString()?.lowercase() ?: ""
        val contentDesc = root.contentDescription?.toString()?.lowercase() ?: ""
        val isButton = root.className?.toString()?.contains("Button") == true
        val isClickable = root.isClickable

        if ((isButton || isClickable) && keywords.any { nodeText.contains(it) || contentDesc.contains(it) }) {
            return AccessibilityNodeInfo.obtain(root)
        }
        for (i in 0 until root.childCount) {
            val child = root.getChild(i) ?: continue
            try {
                val result = findNodeByText(child, keywords)
                if (result != null) return result
            } finally { child.recycle() }
        }
        return null
    }

    private fun logNodeTree(node: AccessibilityNodeInfo, depth: Int) {
        val indent = "  ".repeat(depth)
        val text = node.text?.toString() ?: ""
        val cls = node.className?.toString()?.substringAfterLast(".") ?: ""
        val click = if (node.isClickable) " [CLICKABLE]" else ""
        val desc = node.contentDescription?.toString() ?: ""
        Log.d(TAG, "$indent$cls: '$text' desc='$desc'$click")
        for (i in 0 until node.childCount) {
            val child = node.getChild(i) ?: continue
            try { logNodeTree(child, depth + 1) } finally { child.recycle() }
        }
    }

    // ── LIFECYCLE ───────────────────────────────────────────────

    override fun onInterrupt() {
        Log.d(TAG, "✗ Service interrupted")
        if (isSessionActive) {
            notifyFlutter("error", "Service interrupted")
            resetSession()
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "✗ Service destroyed")
        resetSession()
    }
}
