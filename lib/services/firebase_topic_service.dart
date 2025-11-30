import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseTopicService {
  static const String _subscribedTopicKey = 'subscribed_topic';

  static Future<String?> getSubscribedTopic() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_subscribedTopicKey);
  }

  static Future<void> _saveSubscribedTopic(String topic) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_subscribedTopicKey, topic);
  }

  static Future<void> _clearSubscribedTopic() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_subscribedTopicKey);
  }

  static Future<bool> subscribeToTopic(String topic) async {
    try {
      // Get the current subscribed topic
      final currentTopic = await getSubscribedTopic();

      // If already subscribed to a different topic, unsubscribe first
      if (currentTopic != null && currentTopic != topic) {
        await FirebaseMessaging.instance.unsubscribeFromTopic(currentTopic);
        print('Unsubscribed from previous topic: $currentTopic');
      }

      // Subscribe to the new topic
      await FirebaseMessaging.instance.subscribeToTopic(topic);
      await _saveSubscribedTopic(topic);

      print('Successfully subscribed to topic: $topic');
      return true;
    } catch (e) {
      print('Error subscribing to topic: $e');
      return false;
    }
  }

  static Future<bool> unsubscribeFromCurrentTopic() async {
    try {
      final currentTopic = await getSubscribedTopic();
      if (currentTopic != null) {
        await FirebaseMessaging.instance.unsubscribeFromTopic(currentTopic);
        await _clearSubscribedTopic();
        print('Successfully unsubscribed from topic: $currentTopic');
        return true;
      }
      return true;
    } catch (e) {
      print('Error unsubscribing from topic: $e');
      return false;
    }
  }
}
