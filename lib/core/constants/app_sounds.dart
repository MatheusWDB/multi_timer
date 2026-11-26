class SoundOption {
  final String id;
  final String label;

  const SoundOption({required this.id, required this.label});
}

abstract final class AppSounds {
  static const List<SoundOption> all = [
    SoundOption(id: 'default', label: 'Alarme clássico'),
    SoundOption(id: 'soft_bell', label: 'Sino suave'),
    SoundOption(id: 'digital_beep', label: 'Bip digital'),
    SoundOption(id: 'rooster', label: 'Galo'),
    SoundOption(id: 'cuckoo', label: 'Cuco'),
  ];

  static String labelOf(String id) {
    return all
        .firstWhere((element) => element.id == id, orElse: () => all[0])
        .label;
  }
}
