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
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: 'refreshToken', value: token);
  }

  Future<String?> getToken() async {
    final token = await _storage.read(key: 'authToken');
    return token;
  }

  Future<String?> getRefreshToken() async {
    final refreshToken = await _storage.read(key: 'refreshToken');
    return refreshToken;
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: 'authToken');
  }

  Future<void> deleteRefreshToken() async {
    await _storage.delete(key: 'refreshToken');
  }
}
