import 'dart:async';

import 'package:flutter/services.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/services/sound_previewer.dart';

class MethodChannelSystemSoundPreviewer implements SoundPreviewer {
  static const MethodChannel _channel = MethodChannel(
    'br.com.hematsu.multi_timer/sound_preview',
  );

  final _completed = StreamController<void>.broadcast();

  MethodChannelSystemSoundPreviewer() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onCompleted') _completed.add(null);
    });
  }

  @override
  Future<void> play(String soundId) async {
    try {
      await _channel.invokeMethod<void>('play', {
        'uri': AppSounds.uriOf(soundId),
      });
    } on PlatformException {
      _completed.add(null);
    } on MissingPluginException {
      _completed.add(null);
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException {
      // falha na pré-escuta não pode quebrar a tela.
    } on MissingPluginException {
      // idem.
    }
  }

  @override
  Stream<void> get onCompleted => _completed.stream;

  @override
  Future<void> dispose() async {
    await stop();
    _channel.setMethodCallHandler(null);
    await _completed.close();
  }
}
