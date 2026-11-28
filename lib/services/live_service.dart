import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import '../core/api/api_client.dart';
import '../core/api/models/diagnostico_model.dart';
import '../core/api/models/sesion_model.dart';
import 'live/live_service.dart' as real;

/// Evento de alerta de peligro emitido por `LiveService` (Vía 1) o `VigiaService` (Vía 2).
class AlertaPeligroEvent {
  final String nivel; // "ALTO"
  final String motivo;
  final String origen; // "vigia" | "modelo"
  final DateTime timestamp;

  const AlertaPeligroEvent({
    this.nivel = 'ALTO',
    required this.motivo,
    required this.origen,
    required this.timestamp,
  });
}

/// Adaptador del Modo en Vivo para la UI (`lib/services/live_service.dart`).
/// Mantiene la API pública que consume la UI de Dev 4 y delega todo en el
/// servicio real de Dev 1 (`lib/services/live/live_service.dart`): Gemini Live API
/// con cámara + micrófono, tools y alertas.
/// Ninguna norma se muestra si no viene del RAG del backend.
class LiveService extends ChangeNotifier {
  final ApiClient apiClient;
  final real.LiveService live;

  StreamSubscription<real.AlertaPeligro>? _alertaSub;
  AlertaPeligroEvent? _alertaActiva;
  final List<AlertaSesion> _alertasSesion = [];
  final Set<String> _normasSesion = {};
  DateTime? _inicio;

  LiveService({required this.apiClient, real.LiveService? live})
      : live = live ?? real.LiveService() {
    this.live.addListener(_alCambiarLive);
    _alertaSub = this.live.alertas.listen(_alRecibirAlerta);
  }

  String? get sesionId => live.sesionId;
  bool get conectado => live.estado == real.EstadoLive.enVivo;
  real.EstadoLive get estado => live.estado;
  String? get error => live.error;
  bool get microfonoActivo => live.microfonoActivo;

  /// Cámara compartida con el servicio real (una sola instancia de CameraController).
  CameraController? get camara => live.camara;
  Future<void> prepararCamara() => live.prepararCamara();

  /// Último paso registrado por el modelo con `registrar_paso` (0 si aún no hay).
  int get pasoActualNumero {
    if (live.pasos.isEmpty) return 0;
    final n = live.pasos.last['numero'];
    return n is num ? n.toInt() : live.pasos.length;
  }

  String get pasoActualTitulo {
    if (live.pasos.isNotEmpty) {
      return (live.pasos.last['descripcion'] as String?) ?? '';
    }
    switch (live.estado) {
      case real.EstadoLive.conectando:
        return 'Conectando con Argos…';
      case real.EstadoLive.enVivo:
        return 'En vivo';
      case real.EstadoLive.error:
        return 'Error: ${live.error ?? 'sin conexión'}';
      case real.EstadoLive.desconectado:
        return 'Desconectado';
    }
  }

  /// Lo que Argos está diciendo (transcripción de la voz del modelo).
  String get instruccionActual {
    if (live.transcripcionArgos.isNotEmpty) return live.transcripcionArgos;
    switch (live.estado) {
      case real.EstadoLive.conectando:
        return 'Conectando con Argos…';
      case real.EstadoLive.enVivo:
        return 'Argos te está viendo. Cuéntale qué vas a hacer.';
      case real.EstadoLive.error:
        return 'No se pudo conectar con Argos.';
      case real.EstadoLive.desconectado:
        return 'Sesión detenida.';
    }
  }

  /// Lo que dijo el usuario (transcripción del micrófono).
  String get transcripcion => live.transcripcionUsuario;

  /// Primer pasaje devuelto por `consultar_norma` desde el RAG; null si no hay.
  NormaCitada? get normaActiva {
    final n = live.ultimaNorma;
    if (n == null) return null;
    return NormaCitada(
      codigo: (n['codigo'] as String?) ?? '',
      titulo: (n['titulo'] as String?) ?? '',
      pasaje: (n['pasaje'] as String?) ?? '',
      fuente: (n['fuente'] as String?) ?? '',
      documento: n['documento'] as String?,
    );
  }

  AlertaPeligroEvent? get alertaActiva => _alertaActiva;

  /// Conecta la sesión Live (crea la sesión en el backend si hay API_BASE_URL).
  Future<void> iniciarSesion({
    required String perfil,
    required String tarea,
  }) async {
    _inicio = DateTime.now();
    _alertasSesion.clear();
    _normasSesion.clear();
    await live.iniciar(perfil: perfil, tarea: tarea);
  }

  void toggleMicrofono() => live.setMicrofono(!live.microfonoActivo);

  /// Recibe una alerta ALTO (tool `lanzar_alerta` del modelo Live o `VigiaService`).
  Future<void> dispararAlerta({
    required String motivo,
    required String origen,
  }) async {
    live.dispararAlerta(motivo, origen: origen);
  }

  /// Se invoca cuando el usuario presiona el botón grande "Ya lo corregí" (Sección 6).
  void confirmarAlertaCorregida() {
    _alertaActiva = null;
    notifyListeners();
  }

  /// Cierra la sesión Live y devuelve el resumen: el del backend si respondió;
  /// si no, uno local con los pasos, normas y alertas reales de esta sesión.
  Future<CerrarSesionResponse> cerrarSesion() async {
    final id = live.sesionId;
    await live.detener();
    final cierre = live.ultimoCierre;
    if (cierre != null) return CerrarSesionResponse.fromJson(cierre);

    final pasos = <PasoSesion>[];
    for (var i = 0; i < live.pasos.length; i++) {
      final p = live.pasos[i];
      final numero = p['numero'];
      pasos.add(PasoSesion(
        numero: numero is num ? numero.toInt() : i + 1,
        descripcion: (p['descripcion'] as String?) ?? '',
        normaCodigo: p['norma_codigo'] as String?,
        ts: (p['ts'] as String?) ?? '',
      ));
    }
    return CerrarSesionResponse(
      sesionId: id ?? 'local',
      duracionS: _inicio == null ? 0 : DateTime.now().difference(_inicio!).inSeconds,
      resumen: 'Sesión local: el backend no entregó resumen.',
      pasos: pasos,
      normas: _normasSesion.toList(),
      alertas: List.of(_alertasSesion),
    );
  }

  void _alCambiarLive() {
    final codigo = live.ultimaNorma?['codigo'];
    if (codigo is String && codigo.isNotEmpty) _normasSesion.add(codigo);
    notifyListeners();
  }

  void _alRecibirAlerta(real.AlertaPeligro a) {
    _alertaActiva = AlertaPeligroEvent(
      nivel: 'ALTO',
      motivo: a.motivo,
      origen: a.origen,
      timestamp: a.ts,
    );
    _alertasSesion.add(AlertaSesion(
      motivo: a.motivo,
      origen: a.origen,
      ts: a.ts.toIso8601String(),
    ));
    notifyListeners();
  }

  @override
  void dispose() {
    _alertaSub?.cancel();
    live.removeListener(_alCambiarLive);
    live.dispose();
    super.dispose();
  }
}
