import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_mvc/datasources/services/remote/providers/socket_io_service_provider.dart';
import '../../../datasources/services/remote/providers/api_service_provider.dart';
import '../example_repository.dart';

part 'example_repository_provider.g.dart';

@riverpod
ExampleRepository exampleRepository(ref) {
  return ExampleRepositoryImpl(
    ref.watch(apiServiceProvider),
  );
}
