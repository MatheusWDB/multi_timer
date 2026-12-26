import 'package:multi_timer/domain/services/app_info_service.dart';
import 'package:package_info_plus/package_info_plus.dart';

class PackageInfoAppInfoService implements AppInfoService {
  @override
  Future<String> getVersion() async {
    final info = await PackageInfo.fromPlatform();
    return "${info.version} (${info.buildNumber})";
  }
}
