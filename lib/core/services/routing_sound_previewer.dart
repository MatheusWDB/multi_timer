import 'dart:async';

import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/services/sound_previewer.dart';

class RoutingSoundPreviewer implements SoundPreviewer {
  final SoundPreviewer _assetPreviewer;
  final SoundPreviewer _systemPreviewer;

  final _completed = StreamController<void>.broadcast();
  late final List<StreamSubscription<void>> _subscriptions;

  RoutingSoundPreviewer({
    required this._assetPreviewer,
    required this._systemPreviewer,
  }) {
    _subscriptions = [
      _assetPreviewer.onCompleted.listen(_completed.add),
      _systemPreviewer.onCompleted.listen(_completed.add),
    ];
  }

  @override
  Future<void> play(String soundId) async {
    final isSystem = AppSounds.isSystem(soundId);
    final target = isSystem ? _systemPreviewer : _assetPreviewer;
    final other = isSystem ? _assetPreviewer : _systemPreviewer;

    await other.stop();
    await target.play(soundId);
  }

  @override
  Future<void> stop() async {
    await Future.wait([_assetPreviewer.stop(), _systemPreviewer.stop()]);
  }

  @override
  Stream<void> get onCompleted => _completed.stream;

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await Future.wait([_assetPreviewer.dispose(), _systemPreviewer.dispose()]);
    await _completed.close();
  }
}
