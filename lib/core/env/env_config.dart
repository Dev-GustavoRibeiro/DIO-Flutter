import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  static Future<void> init() async {
    await dotenv.load(fileName: ".env");
  }

  static String get back4AppBaseUrl => dotenv.get('BACK4APP_BASE_URL', fallback: 'https://parseapi.back4app.com');
  static String get back4AppAppId => dotenv.get('BACK4APP_APP_ID', fallback: '');
  static String get back4AppRestApiKey => dotenv.get('BACK4APP_REST_API_KEY', fallback: '');
  static String get viaCepBaseUrl => dotenv.get('VIACEP_BASE_URL', fallback: 'https://viacep.com.br/ws');
}
