/// Modelos de datos para `POST /v1/diagnosticos` y Maestros (Secciones 7.5 y 7.6 de plan.md).

enum NivelSemaforo {
  verde,
  amarillo,
  rojo;

  static NivelSemaforo fromString(String value) {
    switch (value.toLowerCase()) {
      case 'verde':
        return NivelSemaforo.verde;
      case 'amarillo':
        return NivelSemaforo.amarillo;
      case 'rojo':
      default:
        return NivelSemaforo.rojo;
    }
  }

  String get toJsonValue => name;
}

class ProblemaDiagnostico {
  final String titulo;
  final String descripcion;
  final String categoria;

  const ProblemaDiagnostico({
    required this.titulo,
    required this.descripcion,
    required this.categoria,
  });

  factory ProblemaDiagnostico.fromJson(Map<String, dynamic> json) {
    return ProblemaDiagnostico(
      titulo: json['titulo'] as String? ?? 'Diagnóstico técnico',
      descripcion: json['descripcion'] as String? ?? '',
      categoria: json['categoria'] as String? ?? 'electricidad',
    );
  }
}

class BanderasSeguridad {
  final bool involucraGas;
  final bool involucraTableroGeneral;
  final bool trabajoEnAlturaSinProteccion;

  const BanderasSeguridad({
    required this.involucraGas,
    required this.involucraTableroGeneral,
    required this.trabajoEnAlturaSinProteccion,
  });

  bool get fuerzaRojo =>
      involucraGas ||
      involucraTableroGeneral ||
      trabajoEnAlturaSinProteccion;

  factory BanderasSeguridad.fromJson(Map<String, dynamic> json) {
    return BanderasSeguridad(
      involucraGas: json['involucra_gas'] as bool? ?? false,
      involucraTableroGeneral:
          json['involucra_tablero_general'] as bool? ?? false,
      trabajoEnAlturaSinProteccion:
          json['trabajo_en_altura_sin_proteccion'] as bool? ?? false,
    );
  }
}

class SemaforoDiagnostico {
  final NivelSemaforo nivel;
  final String motivo;
  final String? forzadoPorRegla;

  const SemaforoDiagnostico({
    required this.nivel,
    required this.motivo,
    this.forzadoPorRegla,
  });

  factory SemaforoDiagnostico.fromJson(Map<String, dynamic> json) {
    final forzado = json['forzado_por_regla'] as String?;
    // Regla de seguridad #1 (Sección 4): si forzado_por_regla != null, siempre es rojo
    final nivelRaw = forzado != null
        ? NivelSemaforo.rojo
        : NivelSemaforo.fromString(json['nivel'] as String? ?? 'amarillo');
    return SemaforoDiagnostico(
      nivel: nivelRaw,
      motivo: json['motivo'] as String? ?? '',
      forzadoPorRegla: forzado,
    );
  }
}

class NormaCitada {
  final String codigo;
  final String titulo;
  final String pasaje;
  final String fuente;
  final String? documento;

  const NormaCitada({
    required this.codigo,
    required this.titulo,
    required this.pasaje,
    required this.fuente,
    this.documento,
  });

  factory NormaCitada.fromJson(Map<String, dynamic> json) {
    return NormaCitada(
      codigo: json['codigo'] as String? ?? 'RNE EM.010',
      titulo: json['titulo'] as String? ?? 'Instalaciones eléctricas interiores',
      pasaje: json['pasaje'] as String? ?? '',
      fuente: json['fuente'] as String? ??
          'Reglamento Nacional de Edificaciones, Norma EM.010',
      documento: json['documento'] as String?,
    );
  }
}

class MaterialPresupuesto {
  final String nombre;
  final num cantidad;
  final String unidad;
  final num precioMin;
  final num precioMax;
  final String? fuenteUrl;

  const MaterialPresupuesto({
    required this.nombre,
    required this.cantidad,
    required this.unidad,
    required this.precioMin,
    required this.precioMax,
    this.fuenteUrl,
  });

  factory MaterialPresupuesto.fromJson(Map<String, dynamic> json) {
    return MaterialPresupuesto(
      nombre: json['nombre'] as String? ?? '',
      cantidad: json['cantidad'] as num? ?? 1,
      unidad: json['unidad'] as String? ?? 'unidad',
      precioMin: json['precio_min'] as num? ?? 0,
      precioMax: json['precio_max'] as num? ?? 0,
      fuenteUrl: json['fuente_url'] as String?,
    );
  }
}

class PresupuestoResumen {
  final num min;
  final num max;
  final String moneda;
  final String nota;

  const PresupuestoResumen({
    required this.min,
    required this.max,
    this.moneda = 'PEN',
    required this.nota,
  });

  factory PresupuestoResumen.fromJson(Map<String, dynamic> json) {
    return PresupuestoResumen(
      min: json['min'] as num? ?? 0,
      max: json['max'] as num? ?? 0,
      moneda: json['moneda'] as String? ?? 'PEN',
      nota: json['nota'] as String? ?? 'Precios referenciales con fuente',
    );
  }
}

class RiesgoEstadisticoData {
  final String actividad;
  final String periodo;
  final int totalAccidentesMortales;
  final String fuente;
  final String licencia;

  const RiesgoEstadisticoData({
    required this.actividad,
    required this.periodo,
    required this.totalAccidentesMortales,
    required this.fuente,
    required this.licencia,
  });

  factory RiesgoEstadisticoData.fromJson(Map<String, dynamic> json) {
    return RiesgoEstadisticoData(
      actividad: json['actividad'] as String? ?? 'trabajo eléctrico',
      periodo: json['periodo'] as String? ?? '2012-06 a 2024-05',
      totalAccidentesMortales:
          json['total_accidentes_mortales'] as int? ?? 0,
      fuente: json['fuente'] as String? ??
          'Notificaciones de accidentes de trabajo mortales, MTPE, Plataforma Nacional de Datos Abiertos',
      licencia: json['licencia'] as String? ?? 'ODC-By 1.0',
    );
  }
}

class MaestroSugerido {
  final String id;
  final String nombre;
  final String oficio;
  final double distanciaKm;
  final String telefono;
  final bool esFicticio;

  const MaestroSugerido({
    required this.id,
    required this.nombre,
    required this.oficio,
    required this.distanciaKm,
    required this.telefono,
    this.esFicticio = true,
  });

  factory MaestroSugerido.fromJson(Map<String, dynamic> json) {
    return MaestroSugerido(
      id: json['id'] as String? ?? 'mae_01',
      nombre: json['nombre'] as String? ?? 'Maestro especialista',
      oficio: json['oficio'] as String? ?? 'Técnico electricista',
      distanciaKm: (json['distancia_km'] as num?)?.toDouble() ?? 1.2,
      telefono: json['telefono'] as String? ?? '+51 999 000 111',
      esFicticio: json['es_ficticio'] as bool? ?? true,
    );
  }
}

class DiagnosticoResponse {
  final String id;
  final ProblemaDiagnostico problema;
  final BanderasSeguridad banderas;
  final SemaforoDiagnostico semaforo;
  final List<String> epp;
  final List<NormaCitada> normas;
  final List<MaterialPresupuesto> materiales;
  final PresupuestoResumen presupuesto;
  final RiesgoEstadisticoData? riesgoEstadistico;
  final List<MaestroSugerido> maestrosSugeridos;
  final String avisoLegal;
  final int latenciaMs;

  const DiagnosticoResponse({
    required this.id,
    required this.problema,
    required this.banderas,
    required this.semaforo,
    required this.epp,
    required this.normas,
    required this.materiales,
    required this.presupuesto,
    this.riesgoEstadistico,
    required this.maestrosSugeridos,
    required this.avisoLegal,
    required this.latenciaMs,
  });

  /// Regla de seguridad #1 y #2:
  /// Si cualquiera de las banderas críticas está activa o el semáforo es rojo,
  /// el nivel efectivo es siempre ROJO y se bloquea el Modo en Vivo.
  NivelSemaforo get nivelEfectivo =>
      banderas.fuerzaRojo ? NivelSemaforo.rojo : semaforo.nivel;

  bool get bloqueaModoEnVivo => nivelEfectivo == NivelSemaforo.rojo;

  factory DiagnosticoResponse.fromJson(Map<String, dynamic> json) {
    final banderas = BanderasSeguridad.fromJson(
      json['banderas'] as Map<String, dynamic>? ?? const {},
    );
    final semaforoRaw = SemaforoDiagnostico.fromJson(
      json['semaforo'] as Map<String, dynamic>? ?? const {},
    );
    final semaforoFinal = banderas.fuerzaRojo
        ? SemaforoDiagnostico(
            nivel: NivelSemaforo.rojo,
            motivo: semaforoRaw.motivo,
            forzadoPorRegla: semaforoRaw.forzadoPorRegla ??
                (banderas.involucraGas
                    ? 'gas'
                    : banderas.involucraTableroGeneral
                        ? 'tablero_general'
                        : 'altura'),
          )
        : semaforoRaw;

    return DiagnosticoResponse(
      id: json['id'] as String? ?? 'dia_demo',
      problema: ProblemaDiagnostico.fromJson(
        json['problema'] as Map<String, dynamic>? ?? const {},
      ),
      banderas: banderas,
      semaforo: semaforoFinal,
      epp: (json['epp'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      normas: (json['normas'] as List<dynamic>? ?? const [])
          .map((e) => NormaCitada.fromJson(e as Map<String, dynamic>))
          .toList(),
      materiales: (json['materiales'] as List<dynamic>? ?? const [])
          .map((e) => MaterialPresupuesto.fromJson(e as Map<String, dynamic>))
          .toList(),
      presupuesto: PresupuestoResumen.fromJson(
        json['presupuesto'] as Map<String, dynamic>? ?? const {},
      ),
      riesgoEstadistico: json['riesgo_estadistico'] != null
          ? RiesgoEstadisticoData.fromJson(
              json['riesgo_estadistico'] as Map<String, dynamic>,
            )
          : null,
      maestrosSugeridos:
          (json['maestros_sugeridos'] as List<dynamic>? ?? const [])
              .map((e) => MaestroSugerido.fromJson(e as Map<String, dynamic>))
              .toList(),
      avisoLegal: json['aviso_legal'] as String? ??
          'Herramienta de apoyo. No reemplaza a un profesional certificado.',
      latenciaMs: json['latencia_ms'] as int? ?? 1200,
    );
  }
}
