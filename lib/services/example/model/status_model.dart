class StatusModel {
  bool? status;
  int? versionCode;
  String? message;

  StatusModel({this.status, this.versionCode, this.message});

  StatusModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    versionCode = json['version_code'];
    message = json['message'];
  }
}
