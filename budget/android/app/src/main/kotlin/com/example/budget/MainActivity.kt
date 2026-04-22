package com.budget.tracker_app

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.BinaryMessenger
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
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        FlutterEngineCache.getInstance().put(ENGINE_ID, flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        smsBinaryMessenger = messenger
        smsMethodChannel = MethodChannel(messenger, SMS_CHANNEL)
    }

    override fun onDestroy() {
        smsMethodChannel = null
        smsBinaryMessenger = null
        FlutterEngineCache.getInstance().remove(ENGINE_ID)
        super.onDestroy()
    }
}
