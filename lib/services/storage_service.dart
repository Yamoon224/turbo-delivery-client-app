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
        synchronizable: true,
        accountName: 'com.turbo.turbodeliveryclient'),
  );

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'authToken', value: token);
    print("Token sauvegardé: $token");
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: 'refreshToken', value: token);
    print("Refresh token sauvegardé: $token");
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

  Future<void> deleteRefreshToken() async {
    await _storage.delete(key: 'refreshToken');
    print("Refresh token supprimé");
  }
}
