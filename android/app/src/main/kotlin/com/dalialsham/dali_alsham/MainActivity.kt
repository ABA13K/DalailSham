package com.dalialsham.dali_alsham

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Telephony
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val OTP_SMS_CHANNEL = "com.dalialsham.dali_alsham/otp_sms"
        private const val SMS_PERMISSION_REQUEST = 7491
    }

    private var otpSmsChannel: MethodChannel? = null
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingSender = "DlilDimashq"
    private var pendingSinceMillis = 0L
    private var activeSender = "DlilDimashq"
    private var receiverRegistered = false
    private var listening = false

    private val smsReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent == null) return
            val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
            if (messages.isEmpty()) return
            val sender = messages.firstNotNullOfOrNull { it.originatingAddress ?: it.displayOriginatingAddress }
                ?: return
            if (!matchesOtpSender(sender, activeSender)) return
            val body = messages.joinToString("") { it.messageBody ?: "" }
            if (body.isBlank()) return
            deliverSms(sender, body)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        otpSmsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, OTP_SMS_CHANNEL).also { channel ->
            channel.setMethodCallHandler { call, result -> handleOtpSmsCall(call, result) }
        }
    }

    private fun handleOtpSmsCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "startListening" -> {
                val sender = (call.argument<String>("sender") ?: "DlilDimashq").trim().ifEmpty { "DlilDimashq" }
                val since = call.argument<Number>("sinceMillis")?.toLong() ?: 0L
                listening = true
                if (hasReceiveSmsPermission()) {
                    startSmsReceiver(sender)
                    val recent = recentOtpMessage(sender, since)
                    result.success(true)
                    if (recent != null) deliverSms(recent.first, recent.second)
                } else {
                    pendingPermissionResult?.success(false)
                    pendingPermissionResult = result
                    pendingSender = sender
                    pendingSinceMillis = since
                    ActivityCompat.requestPermissions(
                        this,
                        arrayOf(Manifest.permission.RECEIVE_SMS, Manifest.permission.READ_SMS),
                        SMS_PERMISSION_REQUEST,
                    )
                }
            }
            "stopListening" -> {
                listening = false
                stopSmsReceiver()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != SMS_PERMISSION_REQUEST) return
        val result = pendingPermissionResult
        pendingPermissionResult = null
        if (listening && hasReceiveSmsPermission()) {
            startSmsReceiver(pendingSender)
            val recent = recentOtpMessage(pendingSender, pendingSinceMillis)
            result?.success(true)
            if (recent != null) deliverSms(recent.first, recent.second)
        } else {
            result?.success(false)
        }
    }

    private fun hasReceiveSmsPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECEIVE_SMS) ==
            PackageManager.PERMISSION_GRANTED

    private fun hasReadSmsPermission(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.READ_SMS) ==
            PackageManager.PERMISSION_GRANTED

    private fun startSmsReceiver(sender: String) {
        activeSender = sender
        if (receiverRegistered) return
        val filter = IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(smsReceiver, filter, Context.RECEIVER_EXPORTED)
            } else {
                registerReceiver(smsReceiver, filter)
            }
            receiverRegistered = true
        } catch (_: Exception) {
            receiverRegistered = false
        }
    }

    private fun stopSmsReceiver() {
        if (!receiverRegistered) return
        try {
            unregisterReceiver(smsReceiver)
        } catch (_: IllegalArgumentException) {
            // Already unregistered.
        }
        receiverRegistered = false
    }

    private fun recentOtpMessage(sender: String, sinceMillis: Long): Pair<String, String>? {
        if (!hasReadSmsPermission()) return null
        val selection = if (sinceMillis > 0) "${Telephony.Sms.DATE} >= ?" else null
        val selectionArgs = if (sinceMillis > 0) arrayOf(sinceMillis.toString()) else null
        try {
            contentResolver.query(
                Telephony.Sms.Inbox.CONTENT_URI,
                arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY),
                selection,
                selectionArgs,
                "${Telephony.Sms.DATE} DESC",
            )?.use { cursor ->
                while (cursor.moveToNext()) {
                    val address = cursor.getString(0) ?: continue
                    if (!matchesOtpSender(address, sender)) continue
                    val body = cursor.getString(1) ?: continue
                    if (body.isNotBlank()) return address to body
                }
            }
        } catch (_: Exception) {
            // Inbox access is only a fallback for an SMS that arrived while the
            // permission dialog was showing; live broadcasts still work.
        }
        return null
    }

    private fun matchesOtpSender(sender: String, expected: String): Boolean {
        val normalizedSender = normalizeSender(sender)
        val normalizedExpected = normalizeSender(expected)
        if (normalizedSender.isEmpty() || normalizedExpected.isEmpty()) return false
        return normalizedSender == normalizedExpected || normalizedSender.contains(normalizedExpected)
    }

    private fun normalizeSender(value: String): String =
        value.lowercase().filter { it.isLetterOrDigit() }

    private fun deliverSms(sender: String, body: String) {
        otpSmsChannel?.invokeMethod(
            "onOtpSms",
            mapOf("sender" to sender, "body" to body),
        )
    }

    override fun onDestroy() {
        listening = false
        pendingPermissionResult?.success(false)
        pendingPermissionResult = null
        stopSmsReceiver()
        otpSmsChannel?.setMethodCallHandler(null)
        otpSmsChannel = null
        super.onDestroy()
    }
}
