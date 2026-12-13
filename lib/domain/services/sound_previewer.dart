abstract interface class SoundPreviewer {
  Future<void> play(String soundId);

  Future<void> stop();

  Stream<void> get onCompleted;

  Future<void> dispose();
}
