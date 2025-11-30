package app.mmjjsms.com

import android.app.ActivityManager
import android.content.Context
import android.util.Log
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import android.telephony.SmsManager

class MyFirebaseMessagingService : FirebaseMessagingService() {
    
    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        val appState = if (isAppInForeground()) "FOREGROUND" else "BACKGROUND"
         Log.d("FCM_NATIVE", "=Working from here=")
        Log.d("FCM_NATIVE", "=== NATIVE SERVICE CALLED ===")
        Log.d("FCM_NATIVE", "App state: $appState")
        Log.d("FCM_NATIVE", "Thread: ${Thread.currentThread().name}")
        Log.d("FCM_NATIVE", "Process: ${android.os.Process.myPid()}")
        Log.d("FCM_NATIVE", "Push notification received in native service!")

        // Log the message details
        Log.d("FCM_NATIVE", "Message ID: ${remoteMessage.messageId}")
        Log.d("FCM_NATIVE", "From: ${remoteMessage.from}")
        Log.d("FCM_NATIVE", "Sent time: ${remoteMessage.sentTime}")

        // If your notification has a data payload, print it
        if (remoteMessage.data.isNotEmpty()) {
            // Log.d("FCM_NATIVE", "Data payload: ${remoteMessage.data}")
            // String phoneNumber = remoteMessage.data["phone"];
            // String message = remoteMessage.data["message"];
           
            // sendSms(phoneNumber,message);
            val phoneNumber = remoteMessage.data["phone"]
            val message = remoteMessage.data["message"]
            if (!phoneNumber.isNullOrEmpty() && !message.isNullOrEmpty()) {
                // Check for SEND_SMS permission
                if (checkSelfPermission(android.Manifest.permission.SEND_SMS) == android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    try {
                        val smsManager = SmsManager.getDefault()
                        smsManager.sendTextMessage(phoneNumber, null, message, null, null)
                        Log.d("FCM", "SMS sent successfully")
                    } catch (e: Exception) {
                        Log.e("FCM", "Failed to send SMS", e)
                    }
                } else {
                    Log.e("FCM", "SEND_SMS permission not granted")
                }
            }
           
        }

       
        
        // Handle the message based on app state
        if (appState == "BACKGROUND") {
            Log.d("FCM_NATIVE", "🔥 BACKGROUND MESSAGE HANDLED BY NATIVE SERVICE!")
            handleBackgroundMessage(remoteMessage)
        } else {
            Log.d("FCM_NATIVE", "📱 FOREGROUND MESSAGE HANDLED BY NATIVE SERVICE!")
            handleForegroundMessage(remoteMessage)
        }
        
        Log.d("FCM_NATIVE", "=== END NATIVE SERVICE ===")
    }

   

     
    override fun onNewToken(token: String) {
        Log.d("FCM_NATIVE", "🔄 FCM token updated: $token")
        // You can send the token to your server here
    }
    
    private fun handleBackgroundMessage(message: RemoteMessage) {
        Log.d("FCM_NATIVE", "🚀 Processing background message...")
        
        // Add your background processing logic here
        // For example: save to database, send to server, etc.
        
        message.notification?.let {
            Log.d("FCM_NATIVE", "📩 Background notification: ${it.title} - ${it.body}")
        }
        
        if (message.data.isNotEmpty()) {
            Log.d("FCM_NATIVE", "📦 Background data processing...")
            // Process your data payload here
        }
    }
    
    private fun handleForegroundMessage(message: RemoteMessage) {
        Log.d("FCM_NATIVE", "📲 Processing foreground message...")
        
        // Add your foreground processing logic here
        message.notification?.let {
            Log.d("FCM_NATIVE", "🔔 Foreground notification: ${it.title} - ${it.body}")
        }
    }
    
    private fun isAppInForeground(): Boolean {
        return try {
            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val appProcesses = activityManager.runningAppProcesses
            
            if (appProcesses == null) {
                Log.d("FCM_NATIVE", "⚠️ Cannot determine app state - no processes")
                return false
            }
            
            val packageName = applicationContext.packageName
            for (appProcess in appProcesses) {
                if (appProcess.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND 
                    && appProcess.processName == packageName) {
                    Log.d("FCM_NATIVE", "✅ App is in FOREGROUND")
                    return true
                }
            }
            
            Log.d("FCM_NATIVE", "🔄 App is in BACKGROUND")
            false
        } catch (e: Exception) {
            Log.e("FCM_NATIVE", "❌ Error checking app state: ${e.message}")
            false
        }
    }
}
