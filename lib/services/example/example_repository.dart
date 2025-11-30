import 'dart:async';

import 'package:riverpod_mvc/datasources/services/remote/socket_io_service.dart';
import 'package:riverpod_mvc/services/example/model/status_model.dart';

import '../../datasources/services/remote/api_service.dart';
import '../../datasources/services/remote/api_route.dart';
import '../../datasources/models/base_response.dart';
import 'model/referral_status_model.dart';

abstract class ExampleRepository {
  Future<BaseResponse<ReferralStatusModel>> getReferralStatus();

  // Stream<ReferralStatusModel> getReferralUpdates();
}

class ExampleRepositoryImpl implements ExampleRepository {
  final ApiService _apiService;

  ExampleRepositoryImpl(
    this._apiService,
  );

  @override
  Future<BaseResponse<ReferralStatusModel>> getReferralStatus() {
    return _apiService.get(
      ApiRoute.referral.example,
      fromJson: (data) {
        print(data);
        return ReferralStatusModel.fromJson(data);
      },
    );
  }

  // @override
  // Stream<ReferralStatusModel> getReferralUpdates() {
  //   final controller = StreamController<ReferralStatusModel>();

  //   _socketIoService.on("get-referral-status", (json) {
  //     print(json);
  //     final data = ReferralStatusModel.fromJson(json);
  //     controller.add(data);
  //   });

  //   controller.onCancel = () {
  //     _socketIoService.disconnect();
  //     controller.close();
  //   };

  //   return controller.stream; // <-- Return the stream directly!
  // }
}
