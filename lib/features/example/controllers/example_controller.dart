import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../services/example/model/referral_status_model.dart';
import '../../../services/example/providers/example_service_provider.dart';

part 'example_controller.g.dart';

// State class
class ExampleState {
  final bool isLoading;
  final ReferralStatusModel? data;
  final String? error;

  ExampleState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  ExampleState copyWith({
    bool? isLoading,
    ReferralStatusModel? data,
    String? error,
  }) {
    return ExampleState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

// Abstract controller
abstract class IExampleController {
  Future<void> initializedData();
}

@riverpod
class ExampleController extends _$ExampleController
    implements IExampleController {
  @override
  ExampleState build() {
    // Fetch data on first build

    return ExampleState(isLoading: true);
  }

  @override
  Future<void> initializedData() async {
    _fetchReferralStatus();
  }

  Future<void> _fetchReferralStatus() async {
    state = state.copyWith(isLoading: true, error: null);
    final service = ref.read(exampleServiceProvider);
    final result = await service.getReferralStatus();
    if (result.isSuccess) {
      state = state.copyWith(isLoading: false, data: result.data, error: null);
    } else {
      state = state.copyWith(
          isLoading: false, error: result.error ?? "Unknown error");
    }
  }
}
