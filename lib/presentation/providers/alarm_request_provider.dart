import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'alarm_request_provider.g.dart';

@Riverpod(keepAlive: true)
class AlarmRequest extends _$AlarmRequest {
  @override
  int? build() {
    return null;
  }

  void show(int timerId) {
    state = timerId;
  }

  void clear() => state = null;
}
