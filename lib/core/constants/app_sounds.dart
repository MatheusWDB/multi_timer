import 'package:multi_timer/core/constants/notification_constants.dart';

class SoundOption {
  final String id;
  final String label;

  const SoundOption({required this.id, required this.label});
}

abstract final class AppSounds {
  static const List<SoundOption> all = [];

  static const String defaultUri = 'content://settings/system/alarm_alert';

  static const String systemPrefix = 'system:';

  static const String defaultId = '$systemPrefix$defaultUri';

  static const SoundOption defaultOption = SoundOption(
    id: defaultId,
    label: 'Alarme padrão do aparelho',
  );

  static bool isEmbedded(String id) {
    return all.any((option) => option.id == id);
  }

  static String resolve(String id) {
    return isEmbedded(id) || isSystem(id) ? id : defaultId;
  }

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
    return [defaultOption, ...all, ...extra]
        .firstWhere((option) => option.id == id, orElse: () => defaultOption)
        .label;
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
