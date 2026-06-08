package com.planmaster.plan_master

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import androidx.core.app.NotificationCompat
import android.content.SharedPreferences

class LockScreenReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_USER_PRESENT) return

        // SharedPreferences에서 잠금 알림 설정 확인
        val prefs: SharedPreferences = context.getSharedPreferences(
            "FlutterSharedPreferences", Context.MODE_PRIVATE
        )
        val isEnabled = prefs.getBoolean("flutter.lock_notify", false)
        if (!isEnabled) return

        // 알림 채널 생성 (Android 8.0+)
        val channelId = "lock_reminder_channel"
        val notificationManager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                channelId,
                "주간 계획 알림",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "잠금화면 해제 시 이번 주 계획을 표시합니다"
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            }
            notificationManager.createNotificationChannel(channel)
        }

        // 저장된 점수 정보 읽기
        val achievedScore = prefs.getInt("flutter.achieved_score", 0)
        val totalScore = prefs.getInt("flutter.total_score", 0)
        val weekLabel = prefs.getString("flutter.week_label", "이번 주") ?: "이번 주"

        val notification = NotificationCompat.Builder(context, channelId)
            .setSmallIcon(android.R.drawable.ic_menu_agenda)
            .setContentTitle("Plan Master · $weekLabel")
            .setContentText("달성 점수: $achievedScore / $totalScore 점")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setAutoCancel(true)
            .build()

        notificationManager.notify(100, notification)
    }
}
