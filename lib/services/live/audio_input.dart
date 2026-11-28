// Micrófono → PCM 16 bits, 16 kHz, mono (formato de entrada de la Live API).
// Basado en el ejemplo oficial de firebase_ai (example/lib/utils/audio_input.dart).
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

class AudioInput {
  AudioRecorder _recorder = AudioRecorder();

  static const int sampleRate = 16000;
  static const String mimeType = 'audio/pcm;rate=16000';

  /// Pide el permiso de micrófono si hace falta. Devuelve false si lo niegan.
  Future<bool> pedirPermiso() => _recorder.hasPermission();

  /// Empieza a grabar y devuelve el stream de fragmentos PCM.
  Future<Stream<Uint8List>> iniciar() async {
    await detener();
    // Recorder nuevo en cada inicio: evita el error "Stream has already been listened to".
    await _recorder.dispose();
    _recorder = AudioRecorder();

    const config = RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: sampleRate,
      numChannels: 1,
      // voiceCommunication activa la cancelación de eco: así el modelo no se
      // escucha a sí mismo por el parlante.
      androidConfig: AndroidRecordConfig(
        audioSource: AndroidAudioSource.voiceCommunication,
      ),
      iosConfig: IosRecordConfig(categoryOptions: []),
    );
    return _recorder.startStream(config);
  }

  Future<void> detener() async {
    try {
      if (await _recorder.isRecording()) await _recorder.stop();
    } catch (e) {
      debugPrint('AudioInput.detener: $e');
    }
  }

  Future<void> dispose() async {
    await detener();
    await _recorder.dispose();
  }
}
