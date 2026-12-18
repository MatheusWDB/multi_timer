import 'package:multi_timer/core/constants/app_sounds.dart';

abstract interface class SystemSoundService {
  Future<List<SoundOption>> getSystemSounds();
  Future<bool> isAvailable(String soundId);
}
