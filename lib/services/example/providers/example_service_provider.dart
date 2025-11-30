import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'example_repository_provider.dart';
import '../example_service.dart';

part 'example_service_provider.g.dart';

@riverpod
ExampleService exampleService(ref) {
  return ExampleServiceImpl(ref.watch(exampleRepositoryProvider));
}
