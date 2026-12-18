import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/alarm/alarm_ringing_page.dart';
import 'package:multi_timer/presentation/pages/history/history_page.dart';
import 'package:multi_timer/presentation/pages/home/home_page.dart';
import 'package:multi_timer/presentation/pages/presets/presets_page.dart';
import 'package:multi_timer/presentation/pages/settings/settings_page.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/alarm_request_provider.dart';
import 'package:multi_timer/presentation/providers/away_finished_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/history_provider.dart';
import 'package:multi_timer/presentation/providers/sound_catalog_provider.dart';
import 'package:multi_timer/presentation/providers/usecase_providers.dart';
import 'package:multi_timer/presentation/widgets/expired_timers_watcher.dart';
import 'package:multi_timer/presentation/widgets/permission_denied_dialog.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  bool _permissionsChecked = false;
  bool _alarmOpen = false;

  @override
  void initState() {
    super.initState();

    ref.read(soundCatalogProvider);
    
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_permissionsChecked) _checkPermissions();
      await _cleanupHistory();
    });

    ref.listenManual(alarmRequestProvider, (previous, next) {
      if (next != null && !_alarmOpen) {
        _alarmOpen = true;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;

          Navigator.of(context)
              .push(
                MaterialPageRoute(
                  fullscreenDialog: true,
                  builder: (context) => AlarmRingingPage(timerId: next),
                ),
              )
              .then((_) async {
                if (!mounted) return;

                _alarmOpen = false;
                ref.read(alarmRequestProvider.notifier).clear();

                final deviceLock = ref.read(deviceLockServiceProvider);

                if (await deviceLock.isDeviceLocked()) {
                  await SystemNavigator.pop();
                }
              });
        });
      }
    }, fireImmediately: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      _handleResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(awayFinishedTimersProvider, (previous, next) {
      if (next.isEmpty) return;

      final ringingId = ref.read(alarmRequestProvider);
      final toNotify = next.where((timer) => timer.id != ringingId).toList();

      ref.read(awayFinishedTimersProvider.notifier).clear();

      if (toNotify.isEmpty) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            toNotify.length == 1
                ? "${toNotify.first.name} terminou"
                : "${toNotify.length} timers terminaram",
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    });

    return Scaffold(
      body: ExpiredTimersWatcher(
        child: switch (_selectedIndex) {
          0 => const HomePage(),
          1 => const PresetsPage(),
          2 => const HistoryPage(),
          _ => const SettingsPage(),
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) => setState(() {
          _selectedIndex = value;
        }),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Timers',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Presets',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history),
            label: 'Histórico',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }

  Future<void> _checkPermissions() async {
    final permissionProvider = ref.read(permissionServiceProvider);

    final notificationsPermission = await permissionProvider
        .requestNotifications();
    final exactAlarmsPermission = await permissionProvider.requestExactAlarms();

    if ((!notificationsPermission || !exactAlarmsPermission) && mounted) {
      await showPermissionDeniedDialog(
        context,
        message: "Sem isso o alarme pode não tocar com o app fechado.",
        onOpenSettings: permissionProvider.openSettings,
      );
    }

    _permissionsChecked = true;
  }

  Future<void> _cleanupHistory() async {
    final cleanupHistory = ref.read(cleanupHistoryProvider);
    try {
      await cleanupHistory.call();
    } catch (_) {
      // limpeza é uma tarefa de manutenção e não pode atrapalhar o app.
    }
  }

  Future<void> _handleResumed() async {
    await _cleanupHistory();

    if (!mounted) return;

    ref.invalidate(activeTimersProvider);
    ref.invalidate(historyProvider);
  }
}
