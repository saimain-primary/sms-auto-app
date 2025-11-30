class ApiRoute {
  ApiRoute._();
  // Use your local network IP (e.g., 192.168.1.100) instead of localhost for mobile device access
  static const String baseUrl = 'http://mmjjsms.com/api';

  static const String socketUrl = "http://192.168.2.101:4000";
  static final misc = _Misc();
  static final auth = _Authentication();
  static final user = _User();
  static final location = _Location();
  static final product = _Product();
  static final subscription = _Subscriptions();
  static final serviceRequest = _ServiceRequest();
  static final checkout = _Checkout();
  static final referral = _Referral();
}

class _Referral {
  final String example = '/example';
}

class _Misc {
  final String banners = '/banners';
}

class _Authentication {
  final String userLogin = "/login";
  final String userLoginVerify = "/verify";
}

class _User {
  final String userInfo = "/info";
  final String updateName = "/change-name";
  final String updateEmail = "/change-email";
  final String orderHistories = "/orders";
}

class _Location {
  final String states = '/states';
  final String townships = '/townships';
  final String currentUserLocation = "/get-township";
}

class _Product {
  final String products = '/products';
  final String checkCoverage = '/check-coverage';
}

class _Subscriptions {
  final String userSubscriptions = "/subscriptions";
  final String relocate = "/relocate";
}

class _ServiceRequest {
  final String categories = "/service-request-category";
  final String devices = "/service-request-data";
  final String histories = "/service-request";
  final String sendRequest = "/service-request";
}

class _Checkout {
  final String order = "/orders";
}
