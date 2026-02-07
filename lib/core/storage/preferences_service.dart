import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static const _themeKey = 'theme_mode';
  static const _timezoneKey = 'timezone';
  static const _notificationsEnabledKey = 'notifications_enabled';
  static const _onboardingCompleteKey = 'onboarding_complete';
  static const _lastSyncKey = 'last_sync';

  // Theme
  String get themeMode => _prefs.getString(_themeKey) ?? 'dark';
  Future<void> setThemeMode(String mode) => _prefs.setString(_themeKey, mode);

  // Timezone
  String get timezone => _prefs.getString(_timezoneKey) ?? 'UTC';
  Future<void> setTimezone(String tz) => _prefs.setString(_timezoneKey, tz);

  // Notifications
  bool get notificationsEnabled => _prefs.getBool(_notificationsEnabledKey) ?? true;
  Future<void> setNotificationsEnabled(bool enabled) =>
      _prefs.setBool(_notificationsEnabledKey, enabled);

  // Onboarding
  bool get onboardingComplete => _prefs.getBool(_onboardingCompleteKey) ?? false;
  Future<void> setOnboardingComplete(bool complete) =>
      _prefs.setBool(_onboardingCompleteKey, complete);

  // Sync
  DateTime? get lastSync {
    final ms = _prefs.getInt(_lastSyncKey);
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }
  Future<void> setLastSync(DateTime time) =>
      _prefs.setInt(_lastSyncKey, time.millisecondsSinceEpoch);
}
