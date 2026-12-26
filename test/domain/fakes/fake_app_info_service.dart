import 'package:multi_timer/domain/services/app_info_service.dart';

class FakeAppInfoService implements AppInfoService {
  // A versão que o "app" informa. Os testes podem trocar.
  String version = '1.0.0 (1)';

  int getVersionCalls = 0;

  @override
  Future<String> getVersion() async {
    getVersionCalls++;
    return version;
  }
}
