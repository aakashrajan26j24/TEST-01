import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction for offline key-value persistence.
///
/// Backed by [SharedPreferences] on device/web and by [InMemoryLocalStorage]
/// in fast unit/widget tests.
abstract class LocalStorageService {
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<bool> readBool(String key);
  Future<void> writeBool(String key, bool value);
  Future<void> remove(String key);
}

/// Device/web implementation backed by [SharedPreferences].
class SharedPrefsStorageService implements LocalStorageService {
  SharedPrefsStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<SharedPrefsStorageService> create() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return SharedPrefsStorageService(prefs);
  }

  @override
  Future<String?> readString(String key) async => _prefs.getString(key);

  @override
  Future<void> writeString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  Future<bool> readBool(String key) async => _prefs.getBool(key) ?? false;

  @override
  Future<void> writeBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}

/// Pure in-memory storage fallback for tests and previews.
class InMemoryLocalStorage implements LocalStorageService {
  final Map<String, String> _strings = {};
  final Map<String, bool> _bools = {};

  @override
  Future<String?> readString(String key) async => _strings[key];

  @override
  Future<void> writeString(String key, String value) async {
    _strings[key] = value;
  }

  @override
  Future<bool> readBool(String key) async => _bools[key] ?? false;

  @override
  Future<void> writeBool(String key, bool value) async {
    _bools[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _strings.remove(key);
    _bools.remove(key);
  }
}
