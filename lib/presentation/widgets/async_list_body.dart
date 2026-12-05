import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AsyncListBody<T> extends StatelessWidget {
  final AsyncValue<List<T>> value;
  final Widget empty;
  final Widget Function(List<T>) builder;

  const AsyncListBody({
    super.key,
    required this.value,
    required this.empty,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnReload: true,
      loading: () => Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) =>
          Center(child: Text('Não foi possível carregar os dados.')),
      data: (data) {
        if (data.isEmpty) return empty;

        return builder(data);
      },
    );
  }
}
