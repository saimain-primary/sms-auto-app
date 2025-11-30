class AuthUserModel {
  final String userId;
  final String userName;
  final String userPhone;
  final String userEmail;
  final String token;

  AuthUserModel(
      {required this.userId,
      required this.userName,
      required this.userEmail,
      required this.userPhone,
      required this.token});

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      userId: json["user"]["account_id"],
      userName: json["user"]["name"],
      userEmail: json["user"]["email"],
      userPhone: json["user"]["phone"],
      token: json["token"],
    );
  }
}
