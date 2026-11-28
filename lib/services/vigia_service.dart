import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/api/api_client.dart';
import '../core/api/models/sesion_model.dart';
import 'live_service.dart';

/// Servicio del Vigía de Peligro (`lib/services/vigia_service.dart` · Sección 7.4 y 8):
/// Analiza 1 cuadro/s con `/v1/vigia/frame` en paralelo al Modo en Vivo
/// y dispara la alerta "¡PARA!" si `alerta == true`, con enfriamiento de 5 s.
class VigiaService extends ChangeNotifier {
  final ApiClient apiClient;
  final LiveService liveService;

  Timer? _loopTimer;
  bool _monitoreando = false;
  VigiaFrameResponse? _ultimaRespuesta;
  DateTime? _ultimaAlertaTs;

  VigiaService({
    required this.apiClient,
    required this.liveService,
  });

  bool get monitoreando => _monitoreando;
  VigiaFrameResponse? get ultimaRespuesta => _ultimaRespuesta;

  void iniciarMonitoreo({
    required String sesionId,
    Future<String?> Function()? capturarFrameBase64,
  }) {
    detenerMonitoreo();
    _monitoreando = true;
    notifyListeners();

    // En modo real (no mock), ejecuta el loop de 1 cuadro/s contra /v1/vigia/frame
    if (!apiClient.useMock && capturarFrameBase64 != null) {
      _loopTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
        final b64 = await capturarFrameBase64();
        if (b64 == null || b64.isEmpty) return;
        await evaluarFrame(sesionId: sesionId, frameJpegBase64: b64);
      });
    }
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
        final ahora = DateTime.now();
        // Enfriamiento de 5 s por sesión (Sección 7.4)
        if (_ultimaAlertaTs == null ||
            ahora.difference(_ultimaAlertaTs!).inSeconds >= 5) {
          _ultimaAlertaTs = ahora;
          await liveService.dispararAlerta(
            motivo: res.motivo,
            origen: 'vigia',
          );
        }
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
    _loopTimer?.cancel();
    _loopTimer = null;
    _monitoreando = false;
  }

  @override
  void dispose() {
    detenerMonitoreo();
    super.dispose();
  }
}
