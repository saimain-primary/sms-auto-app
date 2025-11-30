import 'package:riverpod_mvc/services/example/model/status_model.dart';

import '../result_model.dart';
import 'example_repository.dart';
import 'model/referral_status_model.dart';

abstract class ExampleService {
  Future<ResultModel<ReferralStatusModel>> getReferralStatus();
  // Stream<ResultModel<ReferralStatusModel>> getReferralUpdates();
}

class ExampleServiceImpl implements ExampleService {
  final ExampleRepository _repository;
  ExampleServiceImpl(this._repository);

  @override
  Future<ResultModel<ReferralStatusModel>> getReferralStatus() async {
    final res = await _repository.getReferralStatus();
    if (res.success) {
      return ResultModel.success(res.data);
    } else {
      return ResultModel.failure(res.msg);
    }
  }

  // @override
  // Stream<ResultModel<ReferralStatusModel>> getReferralUpdates() {
  //   return _repository.getReferralUpdates().map((data) {
  //     try {
  //       return ResultModel.success(data);
  //     } catch (e) {
  //       return ResultModel.failure('Failed to parse status: $e');
  //     }
  //   });
  // }
}
