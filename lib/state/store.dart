import 'package:shared_preferences/shared_preferences.dart';

/// Where the one JSON blob lives.
abstract class ProgressStore {
  Future<String?> load();
  Future<void> save(String blob);
  Future<void> backup(String blob);
}

class DeviceProgressStore implements ProgressStore {
  static const _key = 'numbers.save';
  static const _backupKey = 'numbers.save.backup';

  @override
  Future<String?> load() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> save(String blob) async =>
      (await SharedPreferences.getInstance()).setString(_key, blob);

  @override
  Future<void> backup(String blob) async =>
      (await SharedPreferences.getInstance()).setString(_backupKey, blob);
}

class MemoryProgressStore implements ProgressStore {
  String? blob;
  String? backedUp;

  @override
  Future<String?> load() async => blob;

  @override
  Future<void> save(String b) async => blob = b;

  @override
  Future<void> backup(String b) async => backedUp = b;
}
