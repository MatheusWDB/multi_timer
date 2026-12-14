import 'package:multi_timer/domain/entities/permissions_status.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'permissions_status_provider.g.dart';

@riverpod
Future<PermissionsStatus> permissionsStatus(Ref ref) async {
  return ref.read(permissionServiceProvider).checkStatus();
}
