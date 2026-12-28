package com.mathsprint.math_sprint

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class ReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                context,
                android.Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            if (!granted) return
        }

        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val todayIso = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        val lastCompleted = prefs.getString(KEY_LAST_COMPLETED_DATE, "")
        val isFollowUp = intent.getBooleanExtra("isFollowUp", false)

        // Never nag the user if they already finished today's plan workout.
        if (lastCompleted == todayIso) {
            return
        }

        val title = intent.getStringExtra("title")
            ?: prefs.getString(KEY_TITLE, "Jaafarmath")
            ?: "Jaafarmath"
        val body = if (isFollowUp) {
            intent.getStringExtra("followUpBody")
                ?: prefs.getString(KEY_FOLLOW_UP_BODY, "Don't break your 30-day streak — your workout is waiting!")
                ?: "Your daily plan workout is waiting!"
        } else {
            intent.getStringExtra("body")
                ?: prefs.getString(KEY_BODY, "Ready for today's Jaafarmath workout?")
                ?: "Ready for today's Jaafarmath workout?"
        }

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "Jaafarmath Daily Plan Reminders",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Daily 30-day plan reminders and missed-workout follow-ups"
            }
            manager.createNotificationChannel(channel)
        }

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val contentPendingIntent = PendingIntent.getActivity(
            context,
            if (isFollowUp) 102 else 101,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setContentIntent(contentPendingIntent)
            .build()

        manager.notify(if (isFollowUp) NOTIFICATION_FOLLOW_UP_ID else NOTIFICATION_PRIMARY_ID, notification)
    }

    companion object {
        const val CHANNEL_ID = "jaafarmath_plan_reminders"
        const val NOTIFICATION_PRIMARY_ID = 7001
        const val NOTIFICATION_FOLLOW_UP_ID = 7002
        const val PREFS_NAME = "jaafarmath_reminders"
        const val KEY_LAST_COMPLETED_DATE = "last_completed_date"
        const val KEY_TITLE = "title"
        const val KEY_BODY = "body"
        const val KEY_FOLLOW_UP_BODY = "follow_up_body"
    }
}
