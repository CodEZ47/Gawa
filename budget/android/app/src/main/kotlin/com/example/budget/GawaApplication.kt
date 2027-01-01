package com.budget.tracker_app

import android.app.Application
import android.content.Context
import android.util.Log
import org.json.JSONArray

/**
 * Runs before any activity or broadcast receiver in the app's process.
 *
 * flutter_local_notifications keeps the scheduled notifications as Gson JSON in its
 * own SharedPreferences and re-reads them on boot and after every app update
 * (ScheduledNotificationBootReceiver) and on cancel(). A cache written by an older,
 * R8-obfuscated build has renamed keys; the current plugin then reads entries whose
 * `id` is null and throws a NullPointerException, which kills the process in the boot
 * receiver. Gawa reschedules every reminder from Dart at startup, so an unreadable
 * cache is safe to drop: the reminders come back the next time the app is opened.
 */
class GawaApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        dropUnreadableNotificationCache(this)
    }

    companion object {
        private const val TAG = "GawaApplication"

        // FlutterLocalNotificationsPlugin.SCHEDULED_NOTIFICATIONS (prefs file and key).
        private const val PREFS = "scheduled_notifications"
        private const val KEY = "scheduled_notifications"

        fun dropUnreadableNotificationCache(context: Context) {
            try {
                val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                val json = prefs.getString(KEY, null) ?: return
                if (!isReadable(json)) {
                    prefs.edit().remove(KEY).commit()
                    Log.w(TAG, "Dropped an unreadable scheduled-notification cache; reminders are rescheduled at startup")
                }
            } catch (t: Throwable) {
                // Never let this guard itself stop the app from starting.
                Log.w(TAG, "Could not check the scheduled-notification cache", t)
            }
        }

        /** Readable = a JSON array whose every entry is an object with a numeric "id". */
        internal fun isReadable(json: String): Boolean = try {
            val entries = JSONArray(json)
            (0 until entries.length()).all { entries.optJSONObject(it)?.opt("id") is Number }
        } catch (e: Exception) {
            false
        }
    }
}
