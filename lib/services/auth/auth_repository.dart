import '../../datasources/services/remote/api_route.dart';
import '../../datasources/services/remote/api_service.dart';
import '../../datasources/models/base_response.dart';
import 'model/auth_user_model.dart';
import 'model/login_response_model.dart';

abstract class AuthRepository {
  Future<BaseResponse<LoginResponseModel>> login({required String phoneNumber});
  Future<BaseResponse<AuthUserModel?>> loginVerify(
      {required String phNumber,
      required String requestId,
      required String code});
}

class AuthRepositoryImp implements AuthRepository {
  final ApiService _apiService;
  AuthRepositoryImp(this._apiService);
  @override
  Future<BaseResponse<LoginResponseModel>> login(
      {required String phoneNumber}) {
    return _apiService.post(
      ApiRoute.auth.userLogin,
      body: {"phone": phoneNumber},
      fromJson: (data) => LoginResponseModel.fromJson(data),
    );
  }

  @override
  Future<BaseResponse<AuthUserModel?>> loginVerify(
      {required String phNumber,
      required String requestId,
      required String code}) {
    // return ApiHandler.handle(() => _apiService.post(
    //       ApiRoute.auth.userLoginVerify,
    //       data: {
    //         "phone": phNumber,
    //         "request_id": requestId,
    //         "code": "336699",
    //       },
    //       fromJson: (json) => BaseResponse.fromJson(
    //         json,
    //         (data) => AuthUserModel.fromJson(data),
    //       ),
    //     ));
    return _apiService.post(
      ApiRoute.auth.userLoginVerify,
      body: {
        "phone": phNumber,
        "request_id": requestId,
        "code": code,
      },
      fromJson: (data) => AuthUserModel.fromJson(data),
    );
  }
}
