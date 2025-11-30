import 'package:flutter/services.dart';

class BackgroundSms {
  static const MethodChannel _channel = MethodChannel('background_sms');

  static Future<String?> sendSms({
    required String phone,
    required String msg,
    int? simSlot,
  }) async {
    return await _channel.invokeMethod('sendSms', {
      'phone': phone,
      'msg': msg,
      'simSlot': simSlot,
    });
  }

  static Future<bool> isSupportMultiSim() async {
    return await _channel.invokeMethod('isSupportMultiSim');
  }
}
