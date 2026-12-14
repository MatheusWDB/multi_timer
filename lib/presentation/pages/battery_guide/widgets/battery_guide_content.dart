import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/permissions_status_provider.dart';
import 'package:multi_timer/presentation/widgets/permission_denied_dialog.dart';

class BatteryGuideContent extends ConsumerStatefulWidget {
  const BatteryGuideContent({super.key});

  @override
  ConsumerState<BatteryGuideContent> createState() =>
      _BatteryGuideContentState();
}

class _BatteryGuideContentState extends ConsumerState<BatteryGuideContent>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      ref.invalidate(permissionsStatusProvider);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(permissionsStatusProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => const Center(
            child: Text('Não foi possível carregar os status das permissões.'),
          ),
          data: (data) => ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Text("Permissões", style: Theme.of(context).textTheme.titleLarge),
              _buildPermissionTile(
                title: "Notificações",
                subtitle: "Necessária para o alarme aparecer e tocar",
                granted: data.notifications,
                onTap: _requestNotifications,
              ),
              _buildPermissionTile(
                title: "Alarmes e lembretes",
                subtitle: "Faz o alarme tocar no segundo exato",
                granted: data.exactAlarms,
                onTap: () => _runPermissionAction(
                  () =>
                      ref.read(permissionServiceProvider).requestExactAlarms(),
                ),
              ),
              _buildPermissionTile(
                title: "Bateria sem restrições",
                subtitle: "Evita que o sistema feche o app e silencie o alarme",
                granted: data.batteryUnrestricted,
                onTap: () => _runPermissionAction(
                  () => ref
                      .read(permissionServiceProvider)
                      .requestBatteryUnrestricted(),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.fullscreen),
                title: const Text('Alarme em tela cheia'),
                subtitle: const Text(
                  'Mostra a tela do alarme com o aparelho bloqueado '
                  '(Android 14+)',
                ),
                onTap: () => _runPermissionAction(
                  () => ref
                      .read(permissionServiceProvider)
                      .requestFullScreenIntent(),
                ),
              ),

              SizedBox(height: 30),

              Text(
                'Ajustes extras no HyperOS/MIUI',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Algumas configurações do sistema não podem ser verificadas '
                'automaticamente. Confira os seguintes ajustes:',
              ),
              ListTile(
                leading: Icon(Icons.battery_full),
                title: Text('Economia de bateria'),
                subtitle: Text(
                  'Ajustes do sistema → Apps → Gerenciar apps → Multi Timer → '
                  'Economia de bateria → Sem restrições.',
                ),
              ),
              ListTile(
                leading: Icon(Icons.autorenew),
                title: Text('Início automático'),
                subtitle: Text(
                  'Ative o início automático do Multi Timer para permitir que '
                  'os alarmes voltem a funcionar após reiniciar o aparelho.',
                ),
              ),
              ListTile(
                leading: Icon(Icons.lock_outline),
                title: Text('Bloquear nos apps recentes'),
                subtitle: Text(
                  'Abra os apps recentes e utilize o cadeado para impedir '
                  'que o sistema encerre o Multi Timer.',
                ),
              ),
              ListTile(
                leading: Icon(Icons.notifications_active_outlined),
                title: Text('Notificações na tela de bloqueio'),
                subtitle: Text(
                  'Nas configurações de notificações do app, permita a '
                  'exibição na tela de bloqueio.',
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Os nomes e caminhos dos menus podem variar conforme a versão '
                'do HyperOS ou MIUI.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(permissionServiceProvider).openSettings();
                },
                icon: const Icon(Icons.settings),
                label: const Text('Abrir ajustes do app'),
              ),
            ],
          ),
        );
  }

  Widget _buildPermissionTile({
    required String title,
    required String subtitle,
    required bool granted,
    required VoidCallback? onTap,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(
        granted ? Icons.check_circle : Icons.warning_amber,
        color: granted
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.error,
      ),

      onTap: onTap,
    );
  }

  Future<void> _requestNotifications() async {
    final permissionService = ref.read(permissionServiceProvider);

    await _runPermissionAction(() async {
      final granted = await permissionService.requestNotifications();

      if (!granted && mounted) {
        await showPermissionDeniedDialog(
          context,
          message:
              'As notificações são necessárias para que o alarme '
              'apareça e toque corretamente.',
          onOpenSettings: permissionService.openSettings,
        );
      }

      return granted;
    });
  }

  Future<void> _runPermissionAction(Future<bool> Function() action) async {
    try {
      await action();
    } finally {
      ref.invalidate(permissionsStatusProvider);
    }
  }
}
