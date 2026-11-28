import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/api/api_client.dart';
import '../core/api/models/sesion_model.dart';
import 'live/vigia_service.dart' as real;
import 'live_service.dart';

/// Adaptador del Vigía de Peligro para la UI (`lib/services/vigia_service.dart`).
/// El monitoreo real (1 cuadro/s → `/v1/vigia/frame`, Sección 7.4) lo hace el
/// servicio de Dev 1 (`lib/services/live/vigia_service.dart`) con los mismos
/// cuadros de la cámara del Live; solo corre si hay API_BASE_URL.
class VigiaService extends ChangeNotifier {
  final ApiClient apiClient;
  final LiveService liveService;
  final real.VigiaService _vigia;

  bool _monitoreando = false;
  VigiaFrameResponse? _ultimaRespuesta;

  VigiaService({
    required this.apiClient,
    required this.liveService,
  }) : _vigia = real.VigiaService(liveService.live);

  bool get monitoreando => _monitoreando;
  bool get disponible => _vigia.disponible;
  VigiaFrameResponse? get ultimaRespuesta => _ultimaRespuesta;

  /// Arranca el vigía sobre los cuadros del Live. `sesionId` y
  /// `capturarFrameBase64` se aceptan por compatibilidad, pero no se usan:
  /// el vigía real toma la sesión y los cuadros del `LiveService`.
  void iniciarMonitoreo({
    String? sesionId,
    Future<String?> Function()? capturarFrameBase64,
  }) {
    detenerMonitoreo();
    _vigia.iniciar();
    _monitoreando = _vigia.disponible;
    notifyListeners();
  }

  Future<void> evaluarFrame({
    required String sesionId,
    required String frameJpegBase64,
    bool forceMockDanger = false,
  }) async {
    try {
      final res = await apiClient.enviarFrameVigia(
        sesionId: sesionId,
        frameJpegBase64: frameJpegBase64,
        forceMockDanger: forceMockDanger,
      );
      _ultimaRespuesta = res;
      notifyListeners();
      if (res.alerta) {
        await liveService.dispararAlerta(motivo: res.motivo, origen: 'vigia');
      }
    } catch (_) {
      // No interrumpe el streaming si falla un cuadro individual
    }
  }

  /// Permite disparar inmediatamente la alerta del Vigía durante los ensayos o en modo Mock.
  Future<void> simularPeligroVigia() async {
    await evaluarFrame(
      sesionId: liveService.sesionId ?? 'ses_01J_DEMO_UPC',
      frameJpegBase64: 'mock_frame_llave_arriba_mano_cerca',
      forceMockDanger: true,
    );
  }

  void detenerMonitoreo() {
    _vigia.detener();
    _monitoreando = false;
  }

  @override
  void dispose() {
    detenerMonitoreo();
    super.dispose();
  }
}
