// lib/config/env_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static String get mapsApiKey => dotenv.env['MAPS_API_KEY'] ?? '';

  static Future<void> load() async {
    await dotenv.load(fileName: ".env");
  }
}
