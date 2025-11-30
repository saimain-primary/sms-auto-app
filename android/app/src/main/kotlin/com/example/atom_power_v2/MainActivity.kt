// package app.mmjjsms.com

// import android.os.Build
// import android.telephony.SmsManager
// import io.flutter.embedding.android.FlutterActivity
// import io.flutter.embedding.engine.FlutterEngine
// import io.flutter.plugin.common.MethodChannel

// class MainActivity : FlutterActivity() {

//     private val CHANNEL = "background_sms"

//     override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
//         super.configureFlutterEngine(flutterEngine)

//         MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
//             .setMethodCallHandler { call, result ->
//                 when (call.method) {
//                     "sendSms" -> {
//                         val num: String? = call.argument("phone")
//                         val msg: String? = call.argument("msg")
//                         val simSlot: Int? = call.argument("simSlot")
//                         sendSMS(num, msg, simSlot, result)
//                     }
//                     "isSupportMultiSim" -> {
//                         result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
//                     }
//                     else -> result.notImplemented()
//                 }
//             }
//     }

//     private fun sendSMS(num: String?, msg: String?, simSlot: Int?, result: MethodChannel.Result) {
//         try {
//             if (num.isNullOrEmpty() || msg.isNullOrEmpty()) {
//                 result.error("InvalidArgs", "Phone number or message is empty", null)
//                 return
//             }

//             val smsManager: SmsManager = if (simSlot == null) {
//                 SmsManager.getDefault()
//             } else {
//                 if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
//                     SmsManager.getSmsManagerForSubscriptionId(simSlot)
//                 } else {
//                     SmsManager.getDefault()
//                 }
//             }

//             smsManager.sendTextMessage(num, null, msg, null, null)
//             result.success("Sent")
//         } catch (ex: Exception) {
//             ex.printStackTrace()
//             result.error("Failed", "Sms Not Sent", ex.message)
//         }
//     }
// }
package app.mmjjsms.com

import android.Manifest
import android.content.pm.PackageManager
import android.telephony.SmsManager
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val SMS_CHANNEL = "sms_service"
    private val SMS_PERMISSION_CODE = 101

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // SMS Channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SMS_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "sendSms" -> {
                        val phoneNumber = call.argument<String>("phoneNumber")
                        val message = call.argument<String>("message")
                        
                        if (phoneNumber != null && message != null) {
                            sendSms(phoneNumber, message, result)
                        } else {
                            result.error("INVALID_ARGUMENTS", "Phone number and message are required", null)
                        }
                    }
                    "hasPermission" -> {
                        result.success(hasPermission())
                    }
                    "requestPermission" -> {
                        if (hasPermission()) {
                            result.success(true)
                        } else {
                            requestPermission()
                            result.success(hasPermission())
                        }
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
    }

    private fun sendSms(phoneNumber: String, message: String, result: MethodChannel.Result) {
        try {
            if (!hasPermission()) {
                result.error("NO_PERMISSION", "SMS permission not granted", null)
                return
            }

            val smsManager = SmsManager.getDefault()
            smsManager.sendTextMessage(phoneNumber, null, message, null, null)
            result.success(true)
        } catch (e: Exception) {
            result.error("SMS_FAILED", "Failed to send SMS: ${e.message}", null)
        }
    }

    private fun hasPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.SEND_SMS
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestPermission() {
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.SEND_SMS),
            SMS_PERMISSION_CODE
        )
    }
}
