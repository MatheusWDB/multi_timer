import 'dart:async';

import 'package:multi_timer/domain/services/sound_previewer.dart';

class FakeSoundPreviewer implements SoundPreviewer {
  final List<String> played = [];
  int stopCalls = 0;
  bool disposed = false;

  final _completed = StreamController<void>.broadcast();

  // Simula o som terminando sozinho.
  void complete() => _completed.add(null);

  @override
  Future<void> play(String soundId) async {
    played.add(soundId);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Stream<void> get onCompleted => _completed.stream;

  @override
  Future<void> dispose() async {
    disposed = true;
    await _completed.close();
  }
}
