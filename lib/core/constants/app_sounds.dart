import 'package:multi_timer/core/constants/notification_constants.dart';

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

  static const String systemPrefix = 'system:';

  static bool isSystem(String id) {
    return id.startsWith(systemPrefix);
  }

  static String systemIdOf(String uri) {
    return "$systemPrefix$uri";
  }

  static String uriOf(String id) {
    final prefixLength = systemPrefix.length;
    return id.substring(prefixLength);
  }

  static String channelKeyOf(String id) {
    return isSystem(id) ? 'sys${_hash(id)}' : id;
  }

  static String labelOf(String id, {List<SoundOption> extra = const []}) {
    return [
      ...all,
      ...extra,
    ].firstWhere((option) => option.id == id, orElse: () => all.first).label;
  }

  static String assetPathOf(String id) {
    return "sounds/${NotificationConstants.soundResourcePrefix}$id.mp3";
  }

  static String _hash(String text) {
    var hash = 0x811C9DC5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(16);
  }
}
