import 'diagnostico_model.dart';

/// Modelos de datos para Sesiones Live, Tools, Vigía y Pasaporte (Secciones 7.2, 7.3, 7.4 y 7.6).

class ConfigLiveModel {
  final String modelo;
  final String systemInstruction;
  final List<Map<String, dynamic>> tools;
  final int videoFps;
  final String idioma;

  const ConfigLiveModel({
    required this.modelo,
    required this.systemInstruction,
    required this.tools,
    this.videoFps = 1,
    this.idioma = 'es-PE',
  });

  factory ConfigLiveModel.fromJson(Map<String, dynamic> json) {
    return ConfigLiveModel(
      modelo: json['modelo'] as String? ??
          'gemini-2.5-flash-native-audio-preview-12-2025',
      systemInstruction: json['system_instruction'] as String? ?? '',
      tools: (json['tools'] as List<dynamic>? ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      videoFps: json['video_fps'] as int? ?? 1,
      idioma: json['idioma'] as String? ?? 'es-PE',
    );
  }
}

class SesionResponse {
  final String sesionId;
  final ConfigLiveModel configLive;

  const SesionResponse({
    required this.sesionId,
    required this.configLive,
  });

  factory SesionResponse.fromJson(Map<String, dynamic> json) {
    return SesionResponse(
      sesionId: json['sesion_id'] as String? ?? 'ses_01J_DEMO',
      configLive: ConfigLiveModel.fromJson(
        json['config_live'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class PasoSesion {
  final int numero;
  final String descripcion;
  final String? normaCodigo;
  final String ts;

  const PasoSesion({
    required this.numero,
    required this.descripcion,
    this.normaCodigo,
    required this.ts,
  });

  factory PasoSesion.fromJson(Map<String, dynamic> json) {
    return PasoSesion(
      numero: json['numero'] as int? ?? 1,
      descripcion: json['descripcion'] as String? ?? '',
      normaCodigo: json['norma_codigo'] as String?,
      ts: json['ts'] as String? ?? '',
    );
  }
}

class AlertaSesion {
  final String motivo;
  final String origen; // "vigia" | "modelo"
  final String ts;

  const AlertaSesion({
    required this.motivo,
    required this.origen,
    required this.ts,
  });

  factory AlertaSesion.fromJson(Map<String, dynamic> json) {
    return AlertaSesion(
      motivo: json['motivo'] as String? ?? '',
      origen: json['origen'] as String? ?? 'vigia',
      ts: json['ts'] as String? ?? '',
    );
  }
}

class CerrarSesionResponse {
  final String sesionId;
  final int duracionS;
  final String resumen;
  final List<PasoSesion> pasos;
  final List<String> normas;
  final List<AlertaSesion> alertas;

  const CerrarSesionResponse({
    required this.sesionId,
    required this.duracionS,
    required this.resumen,
    required this.pasos,
    required this.normas,
    required this.alertas,
  });

  factory CerrarSesionResponse.fromJson(Map<String, dynamic> json) {
    return CerrarSesionResponse(
      sesionId: json['sesion_id'] as String? ?? 'ses_01J_DEMO',
      duracionS: json['duracion_s'] as int? ?? 120,
      resumen: json['resumen'] as String? ??
          'Cambio de tomacorriente con línea a tierra.',
      pasos: (json['pasos'] as List<dynamic>? ?? const [])
          .map((e) => PasoSesion.fromJson(e as Map<String, dynamic>))
          .toList(),
      normas: (json['normas'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      alertas: (json['alertas'] as List<dynamic>? ?? const [])
          .map((e) => AlertaSesion.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class VigiaDeteccion {
  final String llaveEstado; // "arriba" | "abajo" | "no_visible"
  final bool manoCercaCables;
  final bool objetoMetalicoCerca;
  final double confianza;

  const VigiaDeteccion({
    required this.llaveEstado,
    required this.manoCercaCables,
    required this.objetoMetalicoCerca,
    required this.confianza,
  });

  factory VigiaDeteccion.fromJson(Map<String, dynamic> json) {
    return VigiaDeteccion(
      llaveEstado: json['llave_estado'] as String? ?? 'no_visible',
      manoCercaCables: json['mano_cerca_cables'] as bool? ?? false,
      objetoMetalicoCerca: json['objeto_metalico_cerca'] as bool? ?? false,
      confianza: (json['confianza'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class VigiaFrameResponse {
  final bool alerta;
  final String nivel;
  final String motivo;
  final VigiaDeteccion deteccion;
  final int latenciaMs;

  const VigiaFrameResponse({
    required this.alerta,
    required this.nivel,
    required this.motivo,
    required this.deteccion,
    required this.latenciaMs,
  });

  factory VigiaFrameResponse.fromJson(Map<String, dynamic> json) {
    return VigiaFrameResponse(
      alerta: json['alerta'] as bool? ?? false,
      nivel: json['nivel'] as String? ?? 'OK',
      motivo: json['motivo'] as String? ?? '',
      deteccion: VigiaDeteccion.fromJson(
        json['deteccion'] as Map<String, dynamic>? ?? const {},
      ),
      latenciaMs: json['latencia_ms'] as int? ?? 450,
    );
  }
}

class TrabajoPasaporte {
  final String sesionId;
  final String titulo;
  final String fecha;
  final List<String> normas;
  final int alertasAtendidas;
  final String? miniaturaUrl;

  const TrabajoPasaporte({
    required this.sesionId,
    required this.titulo,
    required this.fecha,
    required this.normas,
    required this.alertasAtendidas,
    this.miniaturaUrl,
  });

  factory TrabajoPasaporte.fromJson(Map<String, dynamic> json) {
    return TrabajoPasaporte(
      sesionId: json['sesion_id'] as String? ?? '',
      titulo: json['titulo'] as String? ?? '',
      fecha: json['fecha'] as String? ?? '',
      normas: (json['normas'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      alertasAtendidas: json['alertas_atendidas'] as int? ?? 0,
      miniaturaUrl: json['miniatura_url'] as String?,
    );
  }
}

class PasaporteResponse {
  final String maestroId;
  final String maestroNombre;
  final String maestroOficio;
  final String etiqueta;
  final List<TrabajoPasaporte> trabajos;

  const PasaporteResponse({
    required this.maestroId,
    required this.maestroNombre,
    required this.maestroOficio,
    required this.etiqueta,
    required this.trabajos,
  });

  factory PasaporteResponse.fromJson(Map<String, dynamic> json) {
    final maestro = json['maestro'] as Map<String, dynamic>? ?? const {};
    return PasaporteResponse(
      maestroId: maestro['id'] as String? ?? 'mae_demo',
      maestroNombre: maestro['nombre'] as String? ?? 'Carlos M.',
      maestroOficio: maestro['oficio'] as String? ?? 'Instalador electricista',
      etiqueta: json['etiqueta'] as String? ??
          'Portafolio de preparación para certificación MTPE',
      trabajos: (json['trabajos'] as List<dynamic>? ?? const [])
          .map((e) => TrabajoPasaporte.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class MaestrosListResponse {
  final bool datosDeDemostracion;
  final List<MaestroSugerido> maestros;

  const MaestrosListResponse({
    this.datosDeDemostracion = true,
    required this.maestros,
  });

  factory MaestrosListResponse.fromJson(Map<String, dynamic> json) {
    return MaestrosListResponse(
      datosDeDemostracion: json['datos_de_demostracion'] as bool? ?? true,
      maestros: (json['maestros'] as List<dynamic>? ?? const [])
          .map((e) => MaestroSugerido.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
