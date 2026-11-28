// Cámara trasera → 1 foto JPEG por segundo (la Live API admite video a 1 FPS).
// Los mismos cuadros los usa el vigía.
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

class VideoInput {
  CameraController? controller;
  Timer? _timer;
  bool _capturando = false;
  final _frames = StreamController<Uint8List>.broadcast();

  Stream<Uint8List> get frames => _frames.stream;
  bool get lista => controller?.value.isInitialized ?? false;

  /// Inicializa la cámara trasera. Android pide el permiso de cámara aquí.
  Future<void> init() async {
    if (lista) return;
    final camaras = await availableCameras();
    if (camaras.isEmpty) throw Exception('No se encontró ninguna cámara');
    final trasera = camaras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => camaras.first,
    );
    controller = CameraController(
      trasera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    await controller!.initialize();
    try {
      await controller!.setFlashMode(FlashMode.off);
    } catch (_) {}
  }

  void iniciar({Duration intervalo = const Duration(seconds: 1)}) {
    _timer?.cancel();
    _timer = Timer.periodic(intervalo, (_) => _capturar());
  }

  Future<void> _capturar() async {
    final c = controller;
    if (c == null || !c.value.isInitialized || c.value.isTakingPicture || _capturando) return;
    _capturando = true;
    try {
      final foto = await c.takePicture();
      final bytes = await foto.readAsBytes();
      if (!_frames.isClosed) _frames.add(bytes);
    } catch (e) {
      debugPrint('VideoInput._capturar: $e');
    } finally {
      _capturando = false;
    }
  }

  void detener() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    detener();
    await controller?.dispose();
    controller = null;
    await _frames.close();
  }
}
