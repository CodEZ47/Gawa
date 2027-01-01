package com.budget.tracker_app

import android.Manifest
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {

    companion object {
        /** Cached engine id for [SmsReceiver] when the activity messenger is unavailable. */
        const val ENGINE_ID = "gawa_engine"

        /** Must match [SmsService] in Dart (`com.gawa.app/sms`). */
        const val SMS_CHANNEL = "com.gawa.app/sms"

        /**
         * Messenger for [SmsReceiver] when [smsMethodChannel] is null (e.g. brief tear-down race).
         */
        @Volatile
        var smsBinaryMessenger: BinaryMessenger? = null

        /**
         * Registered channel for SMS → Flutter; [SmsReceiver] invokes [SmsService] on Dart side.
         */
        @Volatile
        var smsMethodChannel: MethodChannel? = null

        private const val PERMISSION_REQUEST = 4711

        /** The inbox scan never returns more than this many messages. */
        private const val INBOX_LIMIT = 5000
    }

    private var pendingPermissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        FlutterEngineCache.getInstance().put(ENGINE_ID, flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        smsBinaryMessenger = messenger
        val channel = MethodChannel(messenger, SMS_CHANNEL)
        channel.setMethodCallHandler { call, result -> onDartCall(call, result) }
        smsMethodChannel = channel
    }

    override fun onDestroy() {
        smsMethodChannel = null
        smsBinaryMessenger = null
        FlutterEngineCache.getInstance().remove(ENGINE_ID)
        super.onDestroy()
    }

    /** Calls from Dart [SmsService]: the queue, permissions, and the inbox. */
    private fun onDartCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            // Messages received while no Flutter engine was running.
            "drainPending" -> result.success(SmsQueue.drain(applicationContext))
            "hasPermission" -> {
                val p = permissionFor(call.argument<String>("which"))
                if (p == null) result.error("bad_argument", "unknown permission", null)
                else result.success(granted(p))
            }
            // RECEIVE_SMS and READ_SMS are asked for separately, each only
            // when the feature that needs it is used.
            "requestPermission" -> {
                val p = permissionFor(call.argument<String>("which"))
                when {
                    p == null -> result.error("bad_argument", "unknown permission", null)
                    granted(p) -> result.success(true)
                    pendingPermissionResult != null ->
                        result.error("busy", "a permission request is open", null)
                    else -> {
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(this, arrayOf(p), PERMISSION_REQUEST)
                    }
                }
            }
            "readInbox" -> {
                if (!granted(Manifest.permission.READ_SMS)) {
                    result.error("no_permission", "READ_SMS not granted", null)
                    return
                }
                val since = (call.argument<Number>("since") ?: 0).toLong()
                val main = Handler(Looper.getMainLooper())
                Thread {
                    try {
                        val rows = readInbox(since)
                        main.post { result.success(rows) }
                    } catch (e: Exception) {
                        main.post { result.error("read_failed", e.javaClass.simpleName, null) }
                    }
                }.start()
            }
            else -> result.notImplemented()
        }
    }

    private fun permissionFor(which: String?): String? = when (which) {
        "receive" -> Manifest.permission.RECEIVE_SMS
        "read" -> Manifest.permission.READ_SMS
        else -> null
    }

    private fun granted(p: String) =
        ContextCompat.checkSelfPermission(this, p) == PackageManager.PERMISSION_GRANTED

    @Deprecated("Still delivered to FlutterFragmentActivity")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != PERMISSION_REQUEST) return
        val result = pendingPermissionResult ?: return
        pendingPermissionResult = null
        result.success(
            grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        )
    }

    /** Inbox messages received since [since] (ms), oldest first. */
    private fun readInbox(since: Long): List<Map<String, Any>> {
        val out = ArrayList<Map<String, Any>>()
        contentResolver.query(
            Uri.parse("content://sms/inbox"),
            arrayOf("address", "body", "date", "date_sent"),
            "date >= ?",
            arrayOf(since.toString()),
            "date ASC",
        )?.use { c ->
            val iAddress = c.getColumnIndexOrThrow("address")
            val iBody = c.getColumnIndexOrThrow("body")
            val iDate = c.getColumnIndexOrThrow("date")
            val iSent = c.getColumnIndexOrThrow("date_sent")
            while (c.moveToNext() && out.size < INBOX_LIMIT) {
                val received = c.getLong(iDate)
                val sent = c.getLong(iSent)
                out.add(
                    hashMapOf(
                        "address" to (c.getString(iAddress) ?: ""),
                        "body" to (c.getString(iBody) ?: ""),
                        "receivedAt" to received,
                        "sentAt" to (if (sent > 0) sent else received),
                    )
                )
            }
        }
        return out
    }
}
