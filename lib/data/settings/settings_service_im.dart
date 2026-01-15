import 'package:hive/hive.dart';
import 'models/business_profile_im.dart';
import 'settings_keys_im.dart';

class SettingsServiceIM {
  SettingsServiceIM(this._box);

  final Box _box;

  bool get welcomeSeen =>
      (_box.get(SettingsKeysIM.welcomeSeen, defaultValue: false) as bool);

  Future<void> setWelcomeSeen() => _box.put(SettingsKeysIM.welcomeSeen, true);

  bool get businessCreated =>
      (_box.get(SettingsKeysIM.businessCreated, defaultValue: false) as bool);

  Future<void> setBusinessCreated(bool v) =>
      _box.put(SettingsKeysIM.businessCreated, v);

  DateTime? get businessCreatedAt {
    final raw = _box.get(SettingsKeysIM.businessCreatedAt);
    if (raw is int && raw > 0) {
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }
    return null;
  }

  Future<void> _setBusinessCreatedAtIfEmpty() async {
    final existing = _box.get(SettingsKeysIM.businessCreatedAt);
    if (existing is int && existing > 0) return;

    await _box.put(
      SettingsKeysIM.businessCreatedAt,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  BusinessProfileIM get businessProfile {
    final raw = _box.get(SettingsKeysIM.businessProfile);
    if (raw is Map) return BusinessProfileIM.fromMap(raw);
    return BusinessProfileIM.empty();
  }

  Future<void> saveBusinessProfile(BusinessProfileIM profile) async {
    await _box.put(SettingsKeysIM.businessProfile, profile.toMap());

    final createdNow = profile.name.trim().isNotEmpty;
    final wasCreated = businessCreated;

    await setBusinessCreated(createdNow);

    if (!wasCreated && createdNow) {
      await _setBusinessCreatedAtIfEmpty();
    }
  }

  String get currencyCode =>
      (_box.get(SettingsKeysIM.currencyCode, defaultValue: 'USD') as String);

  String get currencySymbol =>
      (_box.get(SettingsKeysIM.currencySymbol, defaultValue: r'$') as String);

  String get currencyName =>
      (_box.get(SettingsKeysIM.currencyName, defaultValue: 'US Dollar')
          as String);

  Future<void> setCurrency({
    required String code,
    required String symbol,
    required String name,
  }) async {
    await _box.put(SettingsKeysIM.currencyCode, code);
    await _box.put(SettingsKeysIM.currencySymbol, symbol);
    await _box.put(SettingsKeysIM.currencyName, name);
  }
}
