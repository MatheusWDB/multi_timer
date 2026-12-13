import 'package:audioplayers/audioplayers.dart';
import 'package:multi_timer/core/constants/app_sounds.dart';
import 'package:multi_timer/domain/services/sound_previewer.dart';

class AudioplayersSoundPreviewer implements SoundPreviewer {
  final AudioPlayer _audioPlayer;

  AudioplayersSoundPreviewer({required this._audioPlayer});

  @override
  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }

  @override
  Future<void> play(String soundId) async {
    final path = AppSounds.assetPathOf(soundId);

    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(path));
    } catch (_) {
      // falha na pré-escuta não pode quebrar a tela.
    }
  }

  @override
  Future<void> stop() async {
    await _audioPlayer.stop();
  }

  @override
  Stream<void> get onCompleted => _audioPlayer.onPlayerComplete;
}
