import 'package:flutter/services.dart';
// import 'package:ussd_phone_call_sms/ussd_phone_call_sms.dart'; // Commented out for native implementation

@pragma('vm:entry-point')
class SmsService {
  static const MethodChannel _channel = MethodChannel('sms_service');

  @pragma('vm:entry-point')
  static Future<bool> sendSms({
    required String phoneNumber,
    required String message,
  }) async {
    try {
      final bool result = await _channel.invokeMethod('sendSms', {
        'phoneNumber': "+$phoneNumber",
        'message': message,
      });
      return result;
    } on PlatformException catch (e) {
      print("Failed to send SMS: '${e.message}'");
      return false;
    }
  }

  @pragma('vm:entry-point')
  static Future<bool> hasPermission() async {
    try {
      final bool result = await _channel.invokeMethod('hasPermission');
      return result;
    } on PlatformException catch (e) {
      print("Failed to check permission: '${e.message}'");
      return false;
    }
  }

  @pragma('vm:entry-point')
  static Future<bool> requestPermission() async {
    try {
      final bool result = await _channel.invokeMethod('requestPermission');
      return result;
    } on PlatformException catch (e) {
      print("Failed to request permission: '${e.message}'");
      return false;
    }
  }
}
