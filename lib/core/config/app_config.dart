/// Configuración global de entorno para `argos-application` (Sección 5 y 7 de plan.md).
class AppConfig {
  AppConfig._();

  /// URL base del backend (ej. túnel ngrok).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Clave compartida simple enviada en el header `X-Argos-Key`.
  static const String argosApiKey = String.fromEnvironment(
    'ARGOS_API_KEY',
    defaultValue: 'argos-demo-key-2026',
  );

  /// Bandera inicial de mock desde `--dart-define=USE_MOCK=true`.
  /// Por regla de la sección 8 (Dev 4), se inicia en `true` hasta conectar cada endpoint.
  static const bool defaultUseMock = bool.fromEnvironment(
    'USE_MOCK',
    defaultValue: true,
  );

  /// Aviso legal no negociable (Sección 4.3).
  static const String avisoLegalOficial =
      'Herramienta de apoyo. No reemplaza a un profesional certificado.';
}
