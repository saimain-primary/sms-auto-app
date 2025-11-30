import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/example_controller.dart';
import '../../../utils/themes/app_resources.dart';

class ExampleScreen extends ConsumerStatefulWidget {
  const ExampleScreen({super.key});

  @override
  ConsumerState<ExampleScreen> createState() => _ExampleScreenState();
}

class _ExampleScreenState extends ConsumerState<ExampleScreen> {
  late final ExampleController _notifier;
  @override
  void initState() {
    super.initState();
    _notifier = ref.read(exampleControllerProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifier.initializedData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(exampleControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Referral Status'),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
              ? Center(child: Text('Error: ${state.error}'))
              : state.data == null
                  ? const Center(child: Text('No data found'))
                  : SizedBox(),
    );
  }
}
