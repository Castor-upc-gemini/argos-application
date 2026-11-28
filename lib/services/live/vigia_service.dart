// VigiaService: manda los mismos cuadros de la cámara a POST /v1/vigia/frame y,
// si el backend responde alerta, dispara la alerta roja aunque el modelo Live no hable.
import 'dart:async';

import 'package:flutter/foundation.dart';

import 'live_api_client.dart';
import 'live_service.dart';

class VigiaService {
  VigiaService(this._live, {LiveApiClient? api}) : _api = api ?? LiveApiClient.desdeEntorno();

  final LiveService _live;
  final LiveApiClient? _api;
  StreamSubscription<Uint8List>? _sub;
  bool _ocupado = false;

  bool get disponible => _api != null;

  void iniciar() {
    final api = _api;
    if (api == null) {
      debugPrint('[Vigía] Sin API_BASE_URL: el vigía queda apagado.');
      return;
    }
    _sub?.cancel();
    _sub = _live.frames.listen((jpg) async {
      final id = _live.sesionId;
      if (_ocupado || id == null) return; // si el backend tarda, se salta cuadros
      _ocupado = true;
      try {
        final r = await api.vigiaFrame(id, jpg);
        if (r['alerta'] == true) {
          _live.dispararAlerta((r['motivo'] as String?) ?? 'Peligro detectado', origen: 'vigia');
        }
      } catch (e) {
        debugPrint('[Vigía] $e');
      } finally {
        _ocupado = false;
      }
    });
  }

  void detener() {
    _sub?.cancel();
    _sub = null;
  }
}
