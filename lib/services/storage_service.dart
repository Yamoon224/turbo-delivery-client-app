import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();

  factory StorageService() {
    return _instance;
  }

  StorageService._internal();

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'authToken', value: token);
    print("Token sauvegardé: $token");
  }

  Future<String?> getToken() async {
    final token = await _storage.read(key: 'authToken');
    print("Token lu: $token");
    return token;
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'authToken');
    print("Token supprimé");
  }
}
