import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'models/diagnostico_model.dart';
import 'models/sesion_model.dart';

/// Excepción estándar del contrato de API (Sección 7 de plan.md):
/// `{ "error": { "codigo": "MEDIA_INVALIDA", "mensaje": "..." } }`
class ArgosApiException implements Exception {
  final String codigo;
  final String mensaje;

  const ArgosApiException({
    required this.codigo,
    required this.mensaje,
  });

  @override
  String toString() => '[$codigo] $mensaje';
}

/// Cliente HTTP centralizado (`Dio`) con soporte completo para `USE_MOCK=true`
/// y contratos exactos de la Sección 7.
class ApiClient {
  final Dio _dio;
  bool useMock;

  ApiClient({
    String? baseUrl,
    String? apiKey,
    this.useMock = AppConfig.defaultUseMock,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: '${baseUrl ?? AppConfig.apiBaseUrl}/v1',
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              'X-Argos-Key': apiKey ?? AppConfig.argosApiKey,
              'Accept': 'application/json',
            },
          ),
        );

  Dio get dio => _dio;

  // ===========================================================================
  // 7.1 SALUD
  // ===========================================================================
  Future<Map<String, dynamic>> checkHealth() async {
    if (useMock) {
      return {
        'ok': true,
        'mock': true,
        'modelos': {
          'flash': 'gemini-2.5-flash',
          'live': 'gemini-2.5-flash-native-audio-preview-12-2025',
        },
      };
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>('/health');
      return res.data ?? {'ok': false};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ===========================================================================
  // 7.2 SESIONES DEL MODO EN VIVO
  // ===========================================================================
  Future<SesionResponse> crearSesion({
    required String perfil,
    String fuenteCamara = 'celular',
    required String tarea,
  }) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      return SesionResponse.fromJson(MockFixtures.sesionLive);
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/sesiones',
        data: {
          'perfil': perfil,
          'fuente_camara': fuenteCamara,
          'tarea': tarea,
        },
      );
      return SesionResponse.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<CerrarSesionResponse> cerrarSesion(String sesionId) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return CerrarSesionResponse.fromJson(MockFixtures.cerrarSesion);
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/sesiones/$sesionId/cerrar',
      );
      return CerrarSesionResponse.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ===========================================================================
  // 7.3 TOOLS DEL LIVE (FUNCTION CALLING)
  // ===========================================================================
  Future<Map<String, dynamic>> callToolEndpoint(
    String toolName,
    Map<String, dynamic> args,
  ) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return MockFixtures.toolResponse(toolName, args);
    }
    final endpointMap = {
      'consultar_norma': '/tools/consultar_norma',
      'consultar_riesgo_estadistico': '/tools/riesgo_estadistico',
      'registrar_paso': '/tools/registrar_paso',
      'lanzar_alerta': '/tools/lanzar_alerta',
    };
    final path = endpointMap[toolName] ?? '/tools/$toolName';
    try {
      final res = await _dio.post<Map<String, dynamic>>(path, data: args);
      return res.data ?? {'ok': true};
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ===========================================================================
  // 7.4 VIGÍA DE PELIGRO
  // ===========================================================================
  Future<VigiaFrameResponse> enviarFrameVigia({
    required String sesionId,
    required String frameJpegBase64,
    bool forceMockDanger = false,
  }) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return VigiaFrameResponse.fromJson(
        forceMockDanger ? MockFixtures.vigiaAlto : MockFixtures.vigiaOk,
      );
    }
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/vigia/frame',
        data: {
          'sesion_id': sesionId,
          'frame_jpeg_base64': frameJpegBase64,
          'ts': DateTime.now().toIso8601String(),
        },
      );
      return VigiaFrameResponse.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ===========================================================================
  // 7.5 DIAGNÓSTICO MULTIMODAL
  // ===========================================================================
  Future<DiagnosticoResponse> crearDiagnostico({
    String? filePath,
    required String tipoMedia, // "foto" | "video" | "audio"
    required String perfil, // "hogar" | "maestro"
    String? categoria,
    String? descripcion,
    NivelSemaforo? mockVariante,
  }) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 2200));
      final target = mockVariante ?? NivelSemaforo.amarillo;
      switch (target) {
        case NivelSemaforo.rojo:
          return DiagnosticoResponse.fromJson(MockFixtures.diagnosticoRojo);
        case NivelSemaforo.verde:
          return DiagnosticoResponse.fromJson(MockFixtures.diagnosticoVerde);
        case NivelSemaforo.amarillo:
          return DiagnosticoResponse.fromJson(MockFixtures.diagnosticoAmarillo);
      }
    }
    try {
      final formMap = <String, dynamic>{
        'tipo_media': tipoMedia,
        'perfil': perfil,
        if (categoria != null && categoria.isNotEmpty) 'categoria': categoria,
        if (descripcion != null && descripcion.isNotEmpty)
          'descripcion': descripcion,
      };
      if (filePath != null && filePath.isNotEmpty) {
        formMap['media'] = await MultipartFile.fromFile(filePath);
      }
      final formData = FormData.fromMap(formMap);
      final res = await _dio.post<Map<String, dynamic>>(
        '/diagnosticos',
        data: formData,
      );
      return DiagnosticoResponse.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  // ===========================================================================
  // 7.6 P1: PASAPORTE Y MAESTROS CERCANOS
  // ===========================================================================
  Future<PasaporteResponse> obtenerPasaporte(String maestroId) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return PasaporteResponse.fromJson(MockFixtures.pasaporteMaestro);
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/pasaporte/$maestroId',
      );
      return PasaporteResponse.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<MaestrosListResponse> obtenerMaestros({
    String categoria = 'electricidad',
  }) async {
    if (useMock) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      return MaestrosListResponse.fromJson(MockFixtures.maestrosCercanos);
    }
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/maestros',
        queryParameters: {'categoria': categoria},
      );
      return MaestrosListResponse.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ArgosApiException _mapError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      final err = data['error'] as Map<String, dynamic>;
      return ArgosApiException(
        codigo: err['codigo'] as String? ?? 'ERROR_API',
        mensaje: err['mensaje'] as String? ?? 'Error en el servidor de Argos.',
      );
    }
    return ArgosApiException(
      codigo: 'CONEXION_FALLIDA',
      mensaje:
          'No se pudo conectar al backend de Argos (${e.message ?? "sin red"}).',
    );
  }
}

/// Fixtures locales que respetan 100% los esquemas de la Sección 7 de plan.md.
class MockFixtures {
  MockFixtures._();

  static const Map<String, dynamic> diagnosticoAmarillo = {
    'id': 'dia_01J_AMARILLO',
    'problema': {
      'titulo': 'Tomacorriente sin línea a tierra',
      'descripcion':
          'El tomacorriente bipolar existente presenta bornes sulfatados y carece de conductor de puesta a tierra (verde/amarillo) requerido para enchufes de tres espigas.',
      'categoria': 'electricidad',
    },
    'banderas': {
      'involucra_gas': false,
      'involucra_tablero_general': false,
      'trabajo_en_altura_sin_proteccion': false,
    },
    'semaforo': {
      'nivel': 'amarillo',
      'motivo':
          'Requiere cortar la energía de la llave térmica del circuito de tomacorrientes y usar EPP dieléctrico básico.',
      'forzado_por_regla': null,
    },
    'epp': [
      'Guantes dieléctricos Clase 00',
      'Lentes de seguridad policarbonato',
      'Destornillador aislado 1000V',
    ],
    'normas': [
      {
        'codigo': 'RNE EM.010',
        'titulo': 'Instalaciones eléctricas interiores',
        'pasaje':
            'Todos los tomacorrientes deberán ser del tipo con puesta a tierra y conectarse a un conductor de protección continuo en todo el circuito derivado.',
        'fuente': 'Reglamento Nacional de Edificaciones, Norma EM.010',
        'documento': 'EM.010.pdf',
      },
    ],
    'materiales': [
      {
        'nombre': 'Tomacorriente doble con línea a tierra 15A 250V',
        'cantidad': 1,
        'unidad': 'unidad',
        'precio_min': 15,
        'precio_max': 25,
        'fuente_url': null,
      },
      {
        'nombre': 'Cable THW-90 2.5 mm² (14 AWG) verde/amarillo',
        'cantidad': 3,
        'unidad': 'metro',
        'precio_min': 9,
        'precio_max': 15,
        'fuente_url': null,
      },
      {
        'nombre': 'Cinta aislante vinílica 3M Super 33+',
        'cantidad': 1,
        'unidad': 'rollo',
        'precio_min': 11,
        'precio_max': 20,
        'fuente_url': null,
      },
    ],
    'presupuesto': {
      'min': 35,
      'max': 60,
      'moneda': 'PEN',
      'nota': 'Precio de ejemplo · Datos de demostración',
    },
    'riesgo_estadistico': {
      'actividad': 'trabajo eléctrico en edificación',
      'periodo': '2012-06 a 2024-05',
      'total_accidentes_mortales': 142,
      'fuente':
          'Notificaciones de accidentes de trabajo mortales, MTPE, Plataforma Nacional de Datos Abiertos',
      'licencia': 'ODC-By 1.0',
    },
    'maestros_sugeridos': [],
    'aviso_legal':
        'Herramienta de apoyo. No reemplaza a un profesional certificado.',
    'latencia_ms': 1420,
  };

  static const Map<String, dynamic> diagnosticoRojo = {
    'id': 'dia_01J_ROJO',
    'problema': {
      'titulo': 'Intervención en barras de tablero general y acometida',
      'descripcion':
          'Se observan cables de acometida principal sin aislamiento y recalentamiento en el interruptor general del predio. Peligro crítico de arco eléctrico.',
      'categoria': 'electricidad',
    },
    'banderas': {
      'involucra_gas': false,
      'involucra_tablero_general': true,
      'trabajo_en_altura_sin_proteccion': false,
    },
    'semaforo': {
      'nivel': 'rojo',
      'motivo':
          'Regla de seguridad obligatoria: involucra el tablero general o acometida del predio. No intentes realizar este trabajo por tu cuenta.',
      'forzado_por_regla': 'tablero_general',
    },
    'epp': [
      'Careta facial contra arco eléctrico',
      'Guantes dieléctricos certificados',
      'Calzado dieléctrico sin puntera metálica expuesta',
    ],
    'normas': [
      {
        'codigo': 'RNE EM.010',
        'titulo': 'Instalaciones eléctricas interiores · Tableros de distribución',
        'pasaje':
            'Los tableros generales y dispositivos de maniobra principal sólo deberán ser intervenidos por personal electricista calificado con equipamiento de aislamiento y bloqueo.',
        'fuente': 'Reglamento Nacional de Edificaciones, Norma EM.010',
        'documento': 'EM.010.pdf',
      },
    ],
    'materiales': [
      {
        'nombre': 'Interruptor termomagnético general bipolar 40A Riel DIN',
        'cantidad': 1,
        'unidad': 'unidad',
        'precio_min': 45,
        'precio_max': 75,
        'fuente_url': null,
      },
      {
        'nombre': 'Bornera de puesta a tierra para tablero',
        'cantidad': 1,
        'unidad': 'unidad',
        'precio_min': 18,
        'precio_max': 30,
        'fuente_url': null,
      },
    ],
    'presupuesto': {
      'min': 63,
      'max': 105,
      'moneda': 'PEN',
      'nota': 'Precio de ejemplo (solo materiales, requiere maestro)',
    },
    'riesgo_estadistico': {
      'actividad': 'intervención en tablero eléctrico energizado',
      'periodo': '2012-06 a 2024-05',
      'total_accidentes_mortales': 142,
      'fuente':
          'Notificaciones de accidentes de trabajo mortales, MTPE, Plataforma Nacional de Datos Abiertos',
      'licencia': 'ODC-By 1.0',
    },
    'maestros_sugeridos': [
      {
        'id': 'mae_demo_01',
        'nombre': 'Carlos Mendoza R.',
        'oficio': 'Maestro Electricista Industrial y Residencial',
        'distancia_km': 1.2,
        'telefono': '+51 987 654 321',
        'es_ficticio': true,
      },
      {
        'id': 'mae_demo_02',
        'nombre': 'Jorge Quispe H.',
        'oficio': 'Técnico en Instalaciones Eléctricas RNE EM.010',
        'distancia_km': 2.4,
        'telefono': '+51 912 345 678',
        'es_ficticio': true,
      },
    ],
    'aviso_legal':
        'Herramienta de apoyo. No reemplaza a un profesional certificado.',
    'latencia_ms': 1150,
  };

  static const Map<String, dynamic> diagnosticoVerde = {
    'id': 'dia_01J_VERDE',
    'problema': {
      'titulo': 'Reemplazo de placa embellecedora de tomacorriente',
      'descripcion':
          'La tapa plástica exterior está fisurada sin exposición de conductores activos. Es seguro realizar el cambio siguiendo la guía paso a paso.',
      'categoria': 'electricidad',
    },
    'banderas': {
      'involucra_gas': false,
      'involucra_tablero_general': false,
      'trabajo_en_altura_sin_proteccion': false,
    },
    'semaforo': {
      'nivel': 'verde',
      'motivo':
          'No requiere manipular empalmes de cobre. Aun así, se recomienda bajar la llave del circuito por prevención.',
      'forzado_por_regla': null,
    },
    'epp': [
      'Destornillador con mango aislado',
    ],
    'normas': [
      {
        'codigo': 'RNE EM.010',
        'titulo': 'Instalaciones eléctricas interiores',
        'pasaje':
            'Las cajas de salida y tomacorrientes deberán contar con tapas protectoras no combustibles y debidamente aseguradas.',
        'fuente': 'Reglamento Nacional de Edificaciones, Norma EM.010',
        'documento': 'EM.010.pdf',
      },
    ],
    'materiales': [
      {
        'nombre': 'Placa embellecedora doble de policarbonato',
        'cantidad': 1,
        'unidad': 'unidad',
        'precio_min': 6,
        'precio_max': 12,
        'fuente_url': null,
      },
    ],
    'presupuesto': {
      'min': 6,
      'max': 12,
      'moneda': 'PEN',
      'nota': 'Precio de ejemplo · Datos de demostración',
    },
    'riesgo_estadistico': null,
    'maestros_sugeridos': [],
    'aviso_legal':
        'Herramienta de apoyo. No reemplaza a un profesional certificado.',
    'latencia_ms': 890,
  };

  static const Map<String, dynamic> sesionLive = {
    'sesion_id': 'ses_01J_DEMO_UPC',
    'config_live': {
      'modelo': 'gemini-2.5-flash-native-audio-preview-12-2025',
      'system_instruction':
          'Eres Argos, un copiloto de seguridad y normas técnicas peruanas (RNE) para maestros de obra y hogar. Antes de tocar cualquier cable, exige bajar la llave termomagnética del circuito y muéstrala en cámara.',
      'tools': [],
      'video_fps': 1,
      'idioma': 'es-PE',
    },
  };

  static const Map<String, dynamic> cerrarSesion = {
    'sesion_id': 'ses_01J_DEMO_UPC',
    'duracion_s': 105,
    'resumen':
        'Cambio de tomacorriente con verificación de corte en llave térmica y conexión de línea a tierra según RNE EM.010.',
    'pasos': [
      {
        'numero': 1,
        'descripcion':
            'Verificación de tablero y corte de llave térmica del circuito A (Tomacorrientes)',
        'norma_codigo': 'RNE EM.010',
        'ts': '2026-11-28T14:04:15-05:00',
      },
      {
        'numero': 2,
        'descripcion': 'Retiro de tapa del tomacorriente con circuito sin energía',
        'norma_codigo': 'RNE EM.010',
        'ts': '2026-11-28T14:04:55-05:00',
      },
      {
        'numero': 3,
        'descripcion':
            'Conexión de conductor de protección a tierra (borne verde) y fijación firme',
        'norma_codigo': 'RNE EM.010',
        'ts': '2026-11-28T14:05:30-05:00',
      },
    ],
    'normas': ['RNE EM.010'],
    'alertas': [
      {
        'motivo': 'Llave arriba y mano cerca de los cables',
        'origen': 'vigia',
        'ts': '2026-11-28T14:04:40-05:00',
      },
    ],
  };

  static const Map<String, dynamic> vigiaAlto = {
    'alerta': true,
    'nivel': 'ALTO',
    'motivo': 'Llave térmica arriba y mano acercándose a los cables expuestos',
    'deteccion': {
      'llave_estado': 'arriba',
      'mano_cerca_cables': true,
      'objeto_metalico_cerca': false,
      'confianza': 0.91,
    },
    'latencia_ms': 620,
  };

  static const Map<String, dynamic> vigiaOk = {
    'alerta': false,
    'nivel': 'OK',
    'motivo': 'Circuito desenergizado (llave abajo)',
    'deteccion': {
      'llave_estado': 'abajo',
      'mano_cerca_cables': false,
      'objeto_metalico_cerca': false,
      'confianza': 0.89,
    },
    'latencia_ms': 540,
  };

  static const Map<String, dynamic> pasaporteMaestro = {
    'maestro': {
      'id': 'mae_demo',
      'nombre': 'Carlos M.',
      'oficio': 'Instalador electricista',
    },
    'etiqueta': 'Portafolio de preparación para certificación MTPE',
    'trabajos': [
      {
        'sesion_id': 'ses_01J_DEMO_UPC',
        'titulo': 'Cambio de tomacorriente con puesta a tierra',
        'fecha': '2026-11-28T14:05:45-05:00',
        'normas': ['RNE EM.010'],
        'alertas_atendidas': 1,
        'miniatura_url': null,
      },
      {
        'sesion_id': 'ses_01J_PREV_02',
        'titulo': 'Instalación de luminaria LED en circuito de alumbrado',
        'fecha': '2026-11-25T16:20:00-05:00',
        'normas': ['RNE EM.010'],
        'alertas_atendidas': 0,
        'miniatura_url': null,
      },
      {
        'sesion_id': 'ses_01J_PREV_01',
        'titulo': 'Reemplazo de válvula de compuerta en ramal de agua fría',
        'fecha': '2026-11-21T10:15:00-05:00',
        'normas': ['RNE IS.010'],
        'alertas_atendidas': 0,
        'miniatura_url': null,
      },
    ],
  };

  static const Map<String, dynamic> maestrosCercanos = {
    'datos_de_demostracion': true,
    'maestros': [
      {
        'id': 'mae_demo_01',
        'nombre': 'Carlos Mendoza R.',
        'oficio': 'Maestro Electricista Industrial y Residencial',
        'distancia_km': 1.2,
        'telefono': '+51 987 654 321',
        'es_ficticio': true,
      },
      {
        'id': 'mae_demo_02',
        'nombre': 'Jorge Quispe H.',
        'oficio': 'Técnico en Instalaciones Eléctricas RNE EM.010',
        'distancia_km': 2.4,
        'telefono': '+51 912 345 678',
        'es_ficticio': true,
      },
      {
        'id': 'mae_demo_03',
        'nombre': 'Luis Huamán V.',
        'oficio': 'Especialista en Tableros y Puesta a Tierra',
        'distancia_km': 3.1,
        'telefono': '+51 945 112 233',
        'es_ficticio': true,
      },
    ],
  };

  static Map<String, dynamic> toolResponse(
    String toolName,
    Map<String, dynamic> args,
  ) {
    switch (toolName) {
      case 'consultar_norma':
        return {
          'encontrado': true,
          'resultados': [
            {
              'codigo': 'RNE EM.010',
              'titulo': 'Instalaciones eléctricas interiores',
              'pasaje':
                  'Todos los tomacorrientes deberán ser del tipo con puesta a tierra y conectarse a un conductor de protección continuo en todo el circuito derivado.',
              'fuente': 'Reglamento Nacional de Edificaciones, Norma EM.010',
              'documento': 'EM.010.pdf',
            },
          ],
          'latencia_ms': 680,
        };
      case 'consultar_riesgo_estadistico':
        return {
          'actividad': args['actividad'] ?? 'trabajo eléctrico',
          'periodo': '2012-06 a 2024-05',
          'total_accidentes_mortales': 142,
          'desglose': [
            {'categoria': 'Contacto eléctrico directo/indirecto', 'casos': 142}
          ],
          'fuente':
              'Notificaciones de accidentes de trabajo mortales, MTPE, Plataforma Nacional de Datos Abiertos',
          'licencia': 'ODC-By 1.0',
        };
      case 'registrar_paso':
        return {'ok': true, 'paso_id': 'pas_01J_MOCK'};
      case 'lanzar_alerta':
        return {'ok': true, 'alerta_id': 'ale_01J_MOCK'};
      default:
        return {'ok': true};
    }
  }
}
