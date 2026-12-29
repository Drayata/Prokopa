package io.github.drayata.prokopa

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver
import java.util.TimeZone
import org.json.JSONArray

/**
 * Menjaga pengingat tetap di jam yang sama saat zona waktu HP berubah, walau
 * aplikasinya tidak dibuka.
 *
 * shortcut: mengubah simpanan internal flutter_local_notifications, periksa lagi
 * nama kuncinya setiap kali paket itu dinaikkan. Membuka aplikasi selalu
 * menjadwalkan ulang dari database.
 */
class TimeZoneReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_TIMEZONE_CHANGED) return
        val key = "scheduled_notifications"
        val store = context.getSharedPreferences(key, Context.MODE_PRIVATE)
        val reminders = JSONArray(store.getString(key, null) ?: return)
        for (index in 0 until reminders.length()) {
            reminders.getJSONObject(index).put("timeZoneName", TimeZone.getDefault().id)
        }
        store.edit().putString(key, reminders.toString()).commit()
        // Menjadwalkan ulang semua yang tersimpan, sama seperti setelah HP menyala.
        ScheduledNotificationBootReceiver()
            .onReceive(context, Intent(Intent.ACTION_BOOT_COMPLETED))
    }
}
