import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:multi_timer/presentation/pages/history/history_page.dart';
import 'package:multi_timer/presentation/pages/home/home_page.dart';
import 'package:multi_timer/presentation/pages/presets/presets_page.dart';
import 'package:multi_timer/presentation/pages/settings/settings_page.dart';
import 'package:multi_timer/presentation/providers/active_timers_provider.dart';
import 'package:multi_timer/presentation/providers/away_finished_timers_provider.dart';
import 'package:multi_timer/presentation/providers/dependency_providers.dart';
import 'package:multi_timer/presentation/providers/history_provider.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_permissionsChecked) _checkPermissions();
      await _cleanupHistory();
    });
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
      if (next.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              next.length == 1
                  ? "${next.first.name} terminou"
                  : "${next.length} timers terminaram",
            ),
            duration: Duration(seconds: 6),
          ),
        );

        ref.read(awayFinishedTimersProvider.notifier).clear();
      }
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
