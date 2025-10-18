import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  const AppConstants._();

  static const appName = 'ecommerce_flutter';
  static const currencySymbol = '\$';
  static const Map<String, double> coupons = {
    'offer': 0.10,
    'flutter': 0.15,
    'ankara': 0.20,
  };

  /// Google GenAI configuration for virtual try-on.
  static String get googleGenAiApiKey {
    if (dotenv.isInitialized) {
      final value = dotenv.env['GOOGLE_GENAI_API_KEY'];
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return const String.fromEnvironment(
      'GOOGLE_GENAI_API_KEY',
      defaultValue: '',
    );
  }

  static const virtualTryOnModel = 'gemini-2.5-flash-image';
}
