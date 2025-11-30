import '../../datasources/services/local/local_storage_service.dart';
import '../result_model.dart';
import 'auth_repository.dart';

abstract class AuthService {
  Future<ResultModel<String>> login({required String phoneNumber});
  Future<ResultModel<bool>> loginVerify(
      {required String phNumber,
      required String requestId,
      required String code});
  bool hasAuth();
  Future<void> logout();
}

class AuthServiceImpl implements AuthService {
  final AuthRepository _userRepository;

  AuthServiceImpl(this._userRepository);

  @override
  Future<ResultModel<String>> login({required String phoneNumber}) async {
    final res = await _userRepository.login(phoneNumber: phoneNumber);

    if (res.success) {
      return ResultModel.success(res.data?.requestId.toString());
    } else {
      return ResultModel.failure(res.msg);
    }
  }

  @override
  Future<ResultModel<bool>> loginVerify(
      {required String phNumber,
      required String requestId,
      required String code}) async {
    final res = await _userRepository.loginVerify(
        phNumber: phNumber, requestId: requestId, code: code);
    if (res.success) {
      LocalStorageServices.setData(
          LocalStorageKey.token, res.data?.token ?? "");
      return ResultModel.success(true);
    } else {
      return ResultModel.failure(res.msg);
    }
  }

  @override
  Future<void> logout() async {
    LocalStorageServices.deleteData(LocalStorageKey.token);
  }

  @override
  bool hasAuth() {
    final token = LocalStorageServices.getData(LocalStorageKey.token);
    return token.isNotEmpty;
  }
}
