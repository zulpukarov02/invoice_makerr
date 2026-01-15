import 'package:hive/hive.dart';

class InstallDateServiceIM {
  static const String key = 'installed_at_iso';

  static DateTime getOrCreate(Box box) {
    final raw = box.get(key);

    if (raw is String && raw.isNotEmpty) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed;
    }

    final now = DateTime.now();
    box.put(key, now.toIso8601String());
    return now;
  }
}
