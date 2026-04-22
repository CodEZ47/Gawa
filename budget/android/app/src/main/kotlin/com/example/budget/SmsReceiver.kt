package com.budget.tracker_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.telephony.SmsMessage
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

/**
 * Receives [Telephony.Sms.Intents.SMS_RECEIVED_ACTION] and forwards sender + body to Flutter
 * on [MainActivity.SMS_CHANNEL] (method [SMS_METHOD]) — handled by Dart [SmsService].
 */
class SmsReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION != intent.action) return
        val extracted = extractSms(intent) ?: return
        val args = hashMapOf(
            "address" to extracted.first,
            "body" to extracted.second,
        )
        Handler(Looper.getMainLooper()).post {
            deliverToFlutter(args)
        }
    }

    private fun deliverToFlutter(args: HashMap<String, String>) {
        val existing = MainActivity.smsMethodChannel
        if (existing != null) {
            try {
                existing.invokeMethod(
                    SMS_METHOD,
                    args,
                    object : MethodChannel.Result {
                        override fun success(result: Any?) {}
                        override fun error(
                            errorCode: String,
                            errorMessage: String?,
                            errorDetails: Any?,
                        ) {
                        }

                        override fun notImplemented() {}
                    },
                )
            } catch (_: Exception) {
            }
            return
        }
        val messenger = MainActivity.smsBinaryMessenger
            ?: FlutterEngineCache.getInstance()
                .get(MainActivity.ENGINE_ID)
                ?.dartExecutor
                ?.binaryMessenger
            ?: return
        try {
            MethodChannel(messenger, MainActivity.SMS_CHANNEL).invokeMethod(
                SMS_METHOD,
                args,
                object : MethodChannel.Result {
                    override fun success(result: Any?) {}
                    override fun error(
                        errorCode: String,
                        errorMessage: String?,
                        errorDetails: Any?,
                    ) {
                    }

                    override fun notImplemented() {}
                },
            )
        } catch (_: Exception) {
        }
    }

    private fun extractSms(intent: Intent): Pair<String, String>? {
        val bundle: Bundle = intent.extras ?: return null
        val pdus = bundle.get("pdus") as? Array<*> ?: return null
        val format = bundle.getString("format")
        val parts = ArrayList<String>()
        var address: String? = null
        for (pdu in pdus) {
            if (pdu !is ByteArray) continue
            val sms: SmsMessage = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                SmsMessage.createFromPdu(pdu, format)
            } else {
                @Suppress("DEPRECATION")
                SmsMessage.createFromPdu(pdu)
            }
            if (address == null) {
                address = sms.originatingAddress ?: sms.displayOriginatingAddress
            }
            parts.add(sms.messageBody ?: "")
        }
        val body = parts.joinToString(separator = "")
        val from = address?.trim().orEmpty()
        if (from.isEmpty() && body.isEmpty()) return null
        return from to body
    }

    companion object {
        const val SMS_METHOD = "onSms"
    }
}
