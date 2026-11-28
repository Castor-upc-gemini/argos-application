// Cliente HTTP del Modo en Vivo hacia argos-platform (contratos de la sección 7 del plan.md).
// Si no se pasa API_BASE_URL, [LiveApiClient.desdeEntorno] devuelve null y el
// LiveService usa respuestas de prueba locales.
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class LiveApiClient {
  LiveApiClient(String baseUrl, String apiKey)
    : _dio = Dio(
        BaseOptions(
          baseUrl: '$baseUrl/v1',
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'X-Argos-Key': apiKey,
            // Evita la página de aviso de ngrok en el plan gratuito.
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );

  final Dio _dio;

  /// --dart-define=API_BASE_URL=https://xxxx.ngrok-free.app --dart-define=ARGOS_API_KEY=...
  static LiveApiClient? desdeEntorno() {
    const base = String.fromEnvironment('API_BASE_URL');
    const key = String.fromEnvironment('ARGOS_API_KEY');
    if (base.isEmpty) return null;
    return LiveApiClient(base, key);
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, Object?> body) async {
    final r = await _dio.post<Map<String, dynamic>>(path, data: body);
    return r.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> crearSesion({
    String perfil = 'maestro',
    String fuenteCamara = 'celular',
    String? tarea,
  }) => _post('/sesiones', {'perfil': perfil, 'fuente_camara': fuenteCamara, 'tarea': tarea});

  Future<Map<String, dynamic>> cerrarSesion(String sesionId) =>
      _post('/sesiones/$sesionId/cerrar', {});

  /// Despacha una tool del Live a su endpoint: /v1/tools/{endpoint}.
  Future<Map<String, dynamic>> tool(String endpoint, Map<String, Object?> body) =>
      _post('/tools/$endpoint', body);

  Future<Map<String, dynamic>> vigiaFrame(String sesionId, Uint8List jpg) => _post('/vigia/frame', {
    'sesion_id': sesionId,
    'frame_jpeg_base64': base64Encode(jpg),
    'ts': DateTime.now().toIso8601String(),
  });
}
