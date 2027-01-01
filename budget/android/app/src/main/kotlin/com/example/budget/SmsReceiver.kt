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
import org.json.JSONArray
import org.json.JSONObject

/**
 * Receives [Telephony.Sms.Intents.SMS_RECEIVED_ACTION] and forwards sender, body and times to
 * Flutter on [MainActivity.SMS_CHANNEL] (method [SMS_METHOD]) — handled by Dart [SmsService].
 *
 * With no Flutter engine running (the app closed), or when Dart doesn't take it, the message is
 * kept in [SmsQueue] and handed over on the next start ("drainPending"), so it isn't lost.
 */
class SmsReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (Telephony.Sms.Intents.SMS_RECEIVED_ACTION != intent.action) return
        val extracted = extractSms(intent) ?: return
        val args: HashMap<String, Any> = hashMapOf(
            "address" to extracted.address,
            "body" to extracted.body,
            "sentAt" to extracted.sentAt,
            "receivedAt" to System.currentTimeMillis(),
        )
        val app = context.applicationContext
        if (!engineAvailable()) {
            // Stored before onReceive returns: the process may end right after.
            SmsQueue.add(app, args)
            return
        }
        Handler(Looper.getMainLooper()).post {
            deliverToFlutter(app, args)
        }
    }

    private fun engineAvailable(): Boolean =
        MainActivity.smsMethodChannel != null ||
            MainActivity.smsBinaryMessenger != null ||
            FlutterEngineCache.getInstance().get(MainActivity.ENGINE_ID) != null

    private fun deliverToFlutter(app: Context, args: HashMap<String, Any>) {
        val keep = object : MethodChannel.Result {
            override fun success(result: Any?) {}
            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                SmsQueue.add(app, args)
            }

            override fun notImplemented() {
                // Dart hasn't set its handler yet (still starting).
                SmsQueue.add(app, args)
            }
        }
        val channel = MainActivity.smsMethodChannel
            ?: (MainActivity.smsBinaryMessenger
                ?: FlutterEngineCache.getInstance()
                    .get(MainActivity.ENGINE_ID)
                    ?.dartExecutor
                    ?.binaryMessenger)
                ?.let { MethodChannel(it, MainActivity.SMS_CHANNEL) }
        if (channel == null) {
            SmsQueue.add(app, args)
            return
        }
        try {
            channel.invokeMethod(SMS_METHOD, args, keep)
        } catch (_: Exception) {
            SmsQueue.add(app, args)
        }
    }

    private class Extracted(val address: String, val body: String, val sentAt: Long)

    private fun extractSms(intent: Intent): Extracted? {
        val bundle: Bundle = intent.extras ?: return null
        val pdus = bundle.get("pdus") as? Array<*> ?: return null
        val format = bundle.getString("format")
        val parts = ArrayList<String>()
        var address: String? = null
        var sentAt = 0L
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
                sentAt = sms.timestampMillis
            }
            parts.add(sms.messageBody ?: "")
        }
        val body = parts.joinToString(separator = "")
        val from = address?.trim().orEmpty()
        if (from.isEmpty() && body.isEmpty()) return null
        return Extracted(from, body, if (sentAt > 0) sentAt else System.currentTimeMillis())
    }

    companion object {
        const val SMS_METHOD = "onSms"
    }
}

/** Messages kept while the app wasn't running; drained by Dart on start. Local only. */
object SmsQueue {
    private const val PREFS = "gawa_sms_queue"
    private const val KEY = "pending"
    private const val MAX = 500

    private fun read(context: Context): JSONArray {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return try {
            JSONArray(prefs.getString(KEY, "[]"))
        } catch (_: Exception) {
            JSONArray()
        }
    }

    @Synchronized
    fun add(context: Context, args: Map<String, Any>) {
        val list = read(context)
        list.put(JSONObject(args))
        while (list.length() > MAX) list.remove(0)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .edit().putString(KEY, list.toString()).commit()
    }

    @Synchronized
    fun drain(context: Context): List<Map<String, Any>> {
        val list = read(context)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().remove(KEY).commit()
        val out = ArrayList<Map<String, Any>>()
        for (i in 0 until list.length()) {
            val o = list.optJSONObject(i) ?: continue
            out.add(
                hashMapOf(
                    "address" to o.optString("address"),
                    "body" to o.optString("body"),
                    "sentAt" to o.optLong("sentAt"),
                    "receivedAt" to o.optLong("receivedAt"),
                )
            )
        }
        return out
    }
}
