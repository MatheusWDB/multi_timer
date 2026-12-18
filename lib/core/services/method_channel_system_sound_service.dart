import 'package:flutter/services.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/services/system_sound_service.dart';

class MethodChannelSystemSoundService implements SystemSoundService {
  static const MethodChannel _channel = MethodChannel(
    'br.com.hematsu.multi_timer/system_sounds',
  );

  @override
  Future<List<SoundOption>> getSystemSounds() async {
    try {
      final sounds = await _channel.invokeListMethod<Map<dynamic, dynamic>>(
        'getSystemSounds',
      );

      return sounds
              ?.map(
                (sound) => SoundOption(
                  id: AppSounds.systemIdOf(sound['uri'] as String),
                  label: sound['title'] as String,
                ),
              )
              .toList() ??
          [];
    } on PlatformException {
      return [];
    } on MissingPluginException {
      return [];
    }
  }

  @override
  Future<bool> isAvailable(String soundId) async {
    if (!AppSounds.isSystem(soundId)) return true;

    try {
      return await _channel.invokeMethod<bool>('soundExists', {
            'uri': AppSounds.uriOf(soundId),
          }) ??
          false;
    } on PlatformException {
      return true;
    } on MissingPluginException {
      return true;
    }
  }
}
