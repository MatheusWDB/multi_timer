import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/services/system_sound_service.dart';

class FakeSystemSoundService implements SystemSoundService {
  // Os sons que o "sistema" devolve. Os testes preenchem.
  List<SoundOption> sounds = [];

  // Ids que o "sistema" diz que não existem mais.
  final Set<String> unavailable = {};

  // Quando preenchido, getSystemSounds lança este erro.
  Object? error;

  int getSystemSoundsCalls = 0;

  @override
  Future<List<SoundOption>> getSystemSounds() async {
    getSystemSoundsCalls++;
    final failure = error;
    if (failure != null) throw failure;
    return sounds;
  }

  @override
  Future<bool> isAvailable(String soundId) async {
    return !unavailable.contains(soundId);
  }
}
