package com.example.project_chat

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 대화 요청 푸시 채널 — 중요도가 높아야 화면 위로 내려와 보인다. 서버 PushService의 channel_id와 같은 이름.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel(
                    "chat_request",
                    getString(R.string.push_channel_chat_request),
                    NotificationManager.IMPORTANCE_HIGH,
                ),
            )
        }
    }
}
