// Parlante: reproduce en streaming el PCM 24 kHz que responde la Live API,
// y el "¡PARA!" pregrabado desde un asset.
// Basado en el ejemplo oficial de firebase_ai (example/lib/utils/audio_output.dart).
import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

class AudioOutput {
  bool _inicializado = false;
  AudioSource? _stream;
  SoundHandle? _streamHandle;
  AudioSource? _para;

  static const int sampleRate = 24000;
  static const String assetPara = 'assets/audio/para.mp3';

  Future<void> init() async {
    if (_inicializado) return;
    await SoLoud.instance.init(sampleRate: sampleRate, channels: Channels.mono);
    _inicializado = true;
    try {
      _para = await SoLoud.instance.loadAsset(assetPara);
    } catch (e) {
      debugPrint('No se pudo cargar $assetPara (¿falta el archivo?): $e');
    }
  }

  /// Abre un stream nuevo para la voz del modelo.
  Future<void> abrirStream() async {
    if (!SoLoud.instance.isInitialized) return;
    _stream = SoLoud.instance.setBufferStream(
      bufferingType: BufferingType.released,
      bufferingTimeNeeds: 0.3, // segundos: acumula 300 ms antes de reproducir
      sampleRate: sampleRate,
      channels: Channels.mono,
      format: BufferType.s16le,
    );
    _streamHandle = SoLoud.instance.play(_stream!);
  }

  void agregar(Uint8List chunk) {
    final s = _stream;
    if (s != null) SoLoud.instance.addAudioDataStream(s, chunk);
  }

  /// Corta la voz del modelo en seco (interrupción o alerta).
  Future<void> cortarStream() async {
    final s = _stream;
    final h = _streamHandle;
    _stream = null;
    _streamHandle = null;
    if (s == null || h == null) return;
    try {
      SoLoud.instance.setDataIsEnded(s);
      if (SoLoud.instance.getIsValidVoiceHandle(h)) await SoLoud.instance.stop(h);
    } catch (e) {
      debugPrint('AudioOutput.cortarStream: $e');
    }
  }

  /// Corta la voz y vuelve a abrir un stream vacío, listo para la siguiente respuesta.
  Future<void> reiniciarStream() async {
    await cortarStream();
    await abrirStream();
  }

  void reproducirPara() {
    final p = _para;
    if (p != null && SoLoud.instance.isInitialized) SoLoud.instance.play(p, volume: 1.0);
  }

  Future<void> dispose() async {
    await cortarStream();
    if (_inicializado) {
      await SoLoud.instance.disposeAllSources();
      SoLoud.instance.deinit();
      _inicializado = false;
    }
  }
}
