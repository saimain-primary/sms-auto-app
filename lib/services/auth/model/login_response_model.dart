class LoginResponseModel {
  final int requestId;
  final String phoneNo;

  LoginResponseModel({required this.requestId, required this.phoneNo});

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
        requestId: json["request_id"], phoneNo: json["to"]);
  }
}
