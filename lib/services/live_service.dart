import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/api/api_client.dart';
import '../core/api/models/diagnostico_model.dart';
import '../core/api/models/sesion_model.dart';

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

/// Servicio del Modo en Vivo (`lib/services/live_service.dart`).
/// Expone el estado reactivo que consume la UI de Dev 4 y los puntos de conexión
/// para el streaming `firebase_ai` + `flutter_soloud` de Dev 1.
class LiveService extends ChangeNotifier {
  final ApiClient apiClient;

  String? _sesionId;
  bool _conectado = false;
  bool _microfonoActivo = true;
  int _pasoActualNumero = 1;
  String _pasoActualTitulo = 'Verificar corte en llave térmica del circuito';
  String _instruccionActual =
      'Antes de tocar el tomacorriente, muéstrame el tablero y baja la llave térmica del circuito.';
  String _transcripcion =
      'Usuario: “Argos, voy a cambiar este tomacorriente.”';
  NormaCitada? _normaActiva = const NormaCitada(
    codigo: 'RNE EM.010',
    titulo: 'Instalaciones eléctricas interiores',
    pasaje:
        'Todos los tomacorrientes deberán ser del tipo con puesta a tierra y conectarse a un conductor de protección continuo en todo el circuito derivado.',
    fuente: 'Reglamento Nacional de Edificaciones, Norma EM.010',
    documento: 'EM.010.pdf',
  );
  AlertaPeligroEvent? _alertaActiva;

  // Paso del guion interactivo de 90 s (Sección 9) para ensayos y modo Mock
  int _demoGuionIndex = 0;

  LiveService({required this.apiClient});

  String? get sesionId => _sesionId;
  bool get conectado => _conectado;
  bool get microfonoActivo => _microfonoActivo;
  int get pasoActualNumero => _pasoActualNumero;
  String get pasoActualTitulo => _pasoActualTitulo;
  String get instruccionActual => _instruccionActual;
  String get transcripcion => _transcripcion;
  NormaCitada? get normaActiva => _normaActiva;
  AlertaPeligroEvent? get alertaActiva => _alertaActiva;

  /// Inicia la sesión llamando a `POST /v1/sesiones` y prepara el estado Live.
  Future<void> iniciarSesion({
    required String perfil,
    required String tarea,
  }) async {
    final sesion = await apiClient.crearSesion(
      perfil: perfil,
      fuenteCamara: 'celular',
      tarea: tarea,
    );
    _sesionId = sesion.sesionId;
    _conectado = true;
    _demoGuionIndex = 0;
    _pasoActualNumero = 1;
    _pasoActualTitulo = 'Verificar corte en llave térmica del circuito';
    _instruccionActual =
        'Paso 1: Muéstrame el tablero eléctrico y baja la llave térmica del circuito de tomacorrientes antes de acercar la mano.';
    _transcripcion = 'Tú: “Argos, voy a $tarea.”';
    notifyListeners();
  }

  void toggleMicrofono() {
    _microfonoActivo = !_microfonoActivo;
    notifyListeners();
  }

  /// Recibe una alerta ALTO (desde la tool `lanzar_alerta` del modelo Live o desde `VigiaService`).
  Future<void> dispararAlerta({
    required String motivo,
    required String origen,
  }) async {
    _alertaActiva = AlertaPeligroEvent(
      nivel: 'ALTO',
      motivo: motivo,
      origen: origen,
      timestamp: DateTime.now(),
    );
    _instruccionActual =
        '¡ALTO! $motivo. Baja primero la llave térmica del circuito (RNE EM.010).';
    notifyListeners();

    // Registra la alerta en el backend según Sección 7.3 / 7.4
    if (_sesionId != null) {
      unawaited(
        apiClient.callToolEndpoint('lanzar_alerta', {
          'sesion_id': _sesionId,
          'nivel': 'ALTO',
          'motivo': motivo,
          'origen': origen,
        }),
      );
    }
  }

  /// Se invoca cuando el usuario presiona el botón grande "Ya lo corregí" (Sección 6).
  void confirmarAlertaCorregida() {
    _alertaActiva = null;
    _instruccionActual =
        'Bien. Ahora verifica que la llave correcta esté abajo (el piloto LED debe apagarse) antes de retirar la tapa.';
    _transcripcion = 'Tú: “Ya retiré la mano, voy a bajar la llave térmica.”';
    notifyListeners();
  }

  /// Avanza por el guion oficial de 90 segundos de la demo (Sección 9 de plan.md)
  /// para poder ensayar todos los estados o usar `USE_MOCK=true`.
  Future<void> avanzarPasoGuionDemo() async {
    _demoGuionIndex = (_demoGuionIndex + 1) % 4;
    switch (_demoGuionIndex) {
      case 1:
        // Escena 3: Baja la llave equivocada (B Alumbrado) y el LED sigue prendido
        _pasoActualNumero = 1;
        _pasoActualTitulo = 'Corregir llave térmica (Circuito A)';
        _instruccionActual =
            'Bajaste la llave B (Alumbrado), pero el indicador del tomacorriente sigue con energía. Baja la llave A (Tomacorrientes).';
        _transcripcion =
            'Argos Live: “Cuidado, el circuito sigue energizado. Baja la llave A.”';
        break;
      case 2:
        // Escena 4: Baja la llave correcta, el LED se apaga y consulta RAG EM.010
        _pasoActualNumero = 2;
        _pasoActualTitulo = 'Circuito sin energía · Conectar puesta a tierra';
        final ragRes = await apiClient.callToolEndpoint('consultar_norma', {
          'consulta': 'puesta a tierra en tomacorrientes',
          'codigo_norma': 'EM.010',
        });
        final resultados = ragRes['resultados'] as List<dynamic>? ?? const [];
        if (resultados.isNotEmpty) {
          _normaActiva = NormaCitada.fromJson(
            resultados.first as Map<String, dynamic>,
          );
        }
        _instruccionActual =
            'Circuito sin energía confirmado. Según la norma RNE EM.010, conecta el conductor verde/amarillo al borne central de puesta a tierra.';
        _transcripcion =
            'Tool ejecutada: consultar_norma("EM.010") → Pasaje literal recuperado.';
        break;
      case 3:
        // Escena 5: Paso final antes de cerrar
        _pasoActualNumero = 3;
        _pasoActualTitulo = 'Asegurar tapa y verificar ajuste';
        _instruccionActual =
            'Excelente. Asegura los tornillos de fijación, coloca la tapa y ya puedes subir la llave térmica A.';
        _transcripcion = 'Tú: “Listo Argos, ya conecté tierra y aseguré la tapa.”';
        break;
      default:
        _pasoActualNumero = 1;
        _pasoActualTitulo = 'Verificar corte en llave térmica del circuito';
        _instruccionActual =
            'Paso 1: Muéstrame el tablero eléctrico y baja la llave térmica del circuito de tomacorrientes.';
        _transcripcion = 'Tú: “Argos, voy a cambiar este tomacorriente.”';
        break;
    }
    notifyListeners();
  }

  /// Cierra la sesión en el backend (`POST /v1/sesiones/{id}/cerrar`) y devuelve el resumen.
  Future<CerrarSesionResponse> cerrarSesion() async {
    _conectado = false;
    final id = _sesionId ?? 'ses_01J_DEMO_UPC';
    final resumen = await apiClient.cerrarSesion(id);
    notifyListeners();
    return resumen;
  }
}
