// LiveService: conecta cámara + micrófono a la Gemini Live API, reproduce la voz,
// despacha las tools al backend y emite las alertas de peligro.
// Dev 4 solo consume lo público de esta clase (estado, transcripciones, alertas, camara).
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'argos_live_config.dart';
import 'audio_input.dart';
import 'audio_output.dart';
import 'live_api_client.dart';
import 'video_input.dart';

enum EstadoLive { desconectado, conectando, enVivo, error }

class AlertaPeligro {
  AlertaPeligro(this.motivo, this.origen) : ts = DateTime.now();
  final String motivo;
  final String origen; // 'modelo' | 'vigia'
  final DateTime ts;
}

class LiveService extends ChangeNotifier {
  LiveService({LiveApiClient? api}) : _api = api ?? LiveApiClient.desdeEntorno();

  final LiveApiClient? _api;
  final _audioIn = AudioInput();
  final _audioOut = AudioOutput();
  final _video = VideoInput();
  final _alertas = StreamController<AlertaPeligro>.broadcast();

  LiveSession? _sesion;
  StreamSubscription<Uint8List>? _micSub;
  StreamSubscription<Uint8List>? _videoSub;
  bool _nuevoTurno = true;
  bool _cerrado = false;
  bool _deteniendo = false;
  DateTime? _ultimaAlerta;

  // ---------- Estado público para la UI ----------
  EstadoLive estado = EstadoLive.desconectado;
  String? error;
  String? sesionId;
  String transcripcionUsuario = '';
  String transcripcionArgos = ''; // lo que la IA está diciendo: va en el panel de instrucción
  final List<String> log = [];

  /// Primer resultado de la última consulta a consultar_norma que vino del backend (RAG)
  /// con encontrado=true. Es null si no hubo resultado o si se usaron las tools de prueba.
  Map<String, Object?>? ultimaNorma;

  /// Pasos que el modelo registró con registrar_paso durante la sesión.
  final List<Map<String, Object?>> pasos = [];

  /// Respuesta de POST /v1/sesiones/{id}/cerrar de la última sesión (null si no hubo backend).
  Map<String, dynamic>? ultimoCierre;

  /// Con el micrófono apagado se envía silencio: los modelos de audio nativo necesitan
  /// audio de entrada continuo.
  bool microfonoActivo = true;

  void setMicrofono(bool activo) {
    microfonoActivo = activo;
    notifyListeners();
  }

  CameraController? get camara => _video.controller;
  Stream<Uint8List> get frames => _video.frames; // el vigía escucha los mismos cuadros
  Stream<AlertaPeligro> get alertas => _alertas.stream;
  bool get usaBackend => _api != null;

  /// Abre la cámara antes de conectar, para mostrar la vista previa.
  Future<void> prepararCamara() async {
    try {
      await _video.init();
    } catch (e) {
      _fallar('Cámara: $e');
    }
    notifyListeners();
  }

  Future<void> iniciar({String perfil = 'maestro', String? tarea}) async {
    if (estado == EstadoLive.conectando || estado == EstadoLive.enVivo) return;
    estado = EstadoLive.conectando;
    error = null;
    transcripcionUsuario = '';
    transcripcionArgos = '';
    ultimaNorma = null;
    ultimoCierre = null;
    pasos.clear();
    notifyListeners();
    try {
      if (!await _audioIn.pedirPermiso()) throw Exception('Sin permiso de micrófono');
      await _video.init();
      await _audioOut.init();

      sesionId = await _crearSesion(perfil, tarea);

      final modelo = FirebaseAI.googleAI().liveGenerativeModel(
        model: ArgosLiveConfig.modelo,
        systemInstruction: Content.system(ArgosLiveConfig.instruccion),
        tools: ArgosLiveConfig.tools,
        liveGenerationConfig: LiveGenerationConfig(
          responseModalities: [ResponseModalities.audio],
          inputAudioTranscription: AudioTranscriptionConfig(),
          outputAudioTranscription: AudioTranscriptionConfig(),
          // Sin compresión, una sesión con video se corta a los pocos minutos.
          contextWindowCompression: ContextWindowCompressionConfig(slidingWindow: SlidingWindow()),
        ),
      );
      _sesion = await modelo.connect();
      _registrar('Conectado a ${ArgosLiveConfig.modelo}');
      estado = EstadoLive.enVivo;
      notifyListeners();

      unawaited(_escuchar());
      await _audioOut.abrirStream();

      final mic = await _audioIn.iniciar();
      _micSub = mic.listen((chunk) {
        final audio = microfonoActivo ? chunk : Uint8List(chunk.length);
        _enviar(() => _sesion?.sendAudioRealtime(InlineDataPart(AudioInput.mimeType, audio)));
      });

      _video.iniciar();
      _videoSub = _video.frames.listen((jpg) {
        _enviar(() => _sesion?.sendVideoRealtime(InlineDataPart('image/jpeg', jpg)));
      });
    } catch (e) {
      _fallar('$e');
      await detener();
    }
  }

  Future<void> detener() async {
    if (_deteniendo) return;
    _deteniendo = true;
    try {
      await _apagarTodo();
    } finally {
      _deteniendo = false;
    }
  }

  Future<void> _apagarTodo() async {
    await _micSub?.cancel();
    await _videoSub?.cancel();
    _micSub = null;
    _videoSub = null;
    _video.detener();
    await _audioIn.detener();
    await _audioOut.cortarStream();
    try {
      await _sesion?.close();
    } catch (_) {}
    _sesion = null;
    final id = sesionId;
    sesionId = null; // así el vigía deja de enviar y no se cierra dos veces
    if (_api != null && id != null && !id.startsWith('local-')) {
      try {
        ultimoCierre = await _api.cerrarSesion(id);
      } catch (e) {
        _registrar('cerrarSesion falló: $e');
      }
    }
    if (estado != EstadoLive.error) estado = EstadoLive.desconectado;
    notifyListeners();
  }

  /// Manda texto al modelo (ej. para que explique una alerta del vigía).
  void enviarTexto(String texto) => _enviar(() => _sesion?.sendTextRealtime(texto));

  /// Dispara la alerta roja. La usan la tool lanzar_alerta y el VigiaService.
  void dispararAlerta(String motivo, {required String origen}) {
    final ahora = DateTime.now();
    if (_ultimaAlerta != null && ahora.difference(_ultimaAlerta!) < const Duration(seconds: 5)) {
      return; // enfriamiento de 5 s: no repetir la alarma
    }
    _ultimaAlerta = ahora;
    _registrar('ALERTA ($origen): $motivo');
    unawaited(_audioOut.reiniciarStream()); // corta la voz del modelo en seco
    _audioOut.reproducirPara();
    HapticFeedback.vibrate();
    _alertas.add(AlertaPeligro(motivo, origen));
    if (origen == 'vigia') {
      enviarTexto(
        '[Alerta de seguridad detectada por la cámara: $motivo] '
        'Di "¡Para!" y explica en una frase por qué es peligroso y qué debe hacer ahora.',
      );
    }
    final id = sesionId;
    if (_api != null && id != null && !id.startsWith('local-')) {
      unawaited(
        _api.tool('lanzar_alerta', {'sesion_id': id, 'nivel': 'ALTO', 'motivo': motivo, 'origen': origen})
            .catchError((_) => <String, dynamic>{}),
      );
    }
  }

  // ---------- Internos ----------

  Future<String> _crearSesion(String perfil, String? tarea) async {
    final api = _api;
    if (api == null) return 'local-${DateTime.now().millisecondsSinceEpoch}';
    try {
      final r = await api.crearSesion(perfil: perfil, tarea: tarea);
      return (r['sesion_id'] as String?) ?? 'local-${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      _registrar('crearSesion falló, sigo en local: $e');
      return 'local-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<void> _escuchar() async {
    final sesion = _sesion;
    if (sesion == null) return;
    try {
      await for (final respuesta in sesion.receive()) {
        final m = respuesta.message;
        if (m is LiveServerContent) {
          for (final parte in m.modelTurn?.parts ?? const <Part>[]) {
            if (parte is InlineDataPart && parte.mimeType.startsWith('audio')) {
              _audioOut.agregar(parte.bytes);
            }
          }
          final entrada = m.inputTranscription?.text;
          if (entrada != null && entrada.isNotEmpty) transcripcionUsuario += entrada;
          final salida = m.outputTranscription?.text;
          if (salida != null && salida.isNotEmpty) {
            if (_nuevoTurno) {
              transcripcionArgos = '';
              transcripcionUsuario = '';
              _nuevoTurno = false;
            }
            transcripcionArgos += salida;
          }
          if (m.interrupted == true) {
            await _audioOut.reiniciarStream(); // el usuario habló encima: callar
            _nuevoTurno = true;
          }
          if (m.turnComplete == true) _nuevoTurno = true;
          notifyListeners();
        } else if (m is LiveServerToolCall) {
          await _atenderTools(m.functionCalls ?? const []);
        } else if (m is GoingAwayNotice) {
          _registrar('El servidor cerrará la sesión pronto');
        }
      }
      _registrar('La sesión terminó');
    } catch (e) {
      _fallar('Sesión: $e');
    }
    if (estado == EstadoLive.enVivo) {
      estado = EstadoLive.desconectado;
      notifyListeners();
    }
    unawaited(detener()); // apaga micrófono y cámara si la sesión se cayó
  }

  Future<void> _atenderTools(List<FunctionCall> llamadas) async {
    final respuestas = <FunctionResponse>[];
    for (final c in llamadas) {
      _registrar('TOOL ${c.name} ${c.args}');
      Map<String, Object?> resultado;
      try {
        resultado = await _ejecutarTool(c.name, c.args);
      } catch (e) {
        resultado = {'error': 'No se pudo ejecutar ${c.name}: $e'};
      }
      respuestas.add(FunctionResponse(c.name, resultado, id: c.id));
    }
    _enviar(() => _sesion?.sendToolResponse(respuestas));
  }

  Future<Map<String, Object?>> _ejecutarTool(String nombre, Map<String, Object?> args) async {
    final api = _api;
    final id = sesionId ?? '';
    switch (nombre) {
      case 'lanzar_alerta':
        dispararAlerta((args['motivo'] as String?) ?? 'Peligro detectado', origen: 'modelo');
        return {'ok': true};
      case 'consultar_norma':
        if (api != null && !id.startsWith('local-')) {
          try {
            final r = await api.tool('consultar_norma', args);
            ultimaNorma = _primerResultado(r);
            notifyListeners();
            return r;
          } catch (e) {
            _registrar('consultar_norma: backend no respondió, uso prueba local: $e');
          }
        }
        ultimaNorma = null;
        notifyListeners();
        return _StubTools.norma;
      case 'consultar_riesgo_estadistico':
        if (api != null && !id.startsWith('local-')) {
          try {
            return await api.tool('riesgo_estadistico', args);
          } catch (e) {
            _registrar('riesgo_estadistico: backend no respondió, uso prueba local: $e');
          }
        }
        return _StubTools.riesgo;
      case 'registrar_paso':
        pasos.add({...args, 'ts': DateTime.now().toIso8601String()});
        notifyListeners();
        if (api != null && !id.startsWith('local-')) {
          try {
            return await api.tool('registrar_paso', {...args, 'sesion_id': id});
          } catch (e) {
            _registrar('registrar_paso: backend no respondió, queda solo local: $e');
          }
        }
        return {'ok': true, 'paso_id': 'local'};
      default:
        return {'error': 'Tool no declarada: $nombre'};
    }
  }

  static Map<String, Object?>? _primerResultado(Map<String, dynamic> r) {
    if (r['encontrado'] != true) return null;
    final resultados = r['resultados'];
    if (resultados is! List || resultados.isEmpty) return null;
    final primero = resultados.first;
    return primero is Map ? Map<String, Object?>.from(primero) : null;
  }

  void _enviar(Future<void>? Function() envio) {
    try {
      envio()?.catchError((Object e) => _registrar('Error al enviar: $e'));
    } catch (e) {
      _registrar('Error al enviar: $e');
    }
  }

  void _registrar(String linea) {
    debugPrint('[Live] $linea');
    log.insert(0, '${DateTime.now().toIso8601String().substring(11, 19)}  $linea');
    if (log.length > 80) log.removeLast();
    notifyListeners();
  }

  void _fallar(String mensaje) {
    error = mensaje;
    estado = EstadoLive.error;
    _registrar('ERROR $mensaje');
  }

  @override
  void notifyListeners() {
    if (!_cerrado) super.notifyListeners();
  }

  @override
  void dispose() {
    _cerrado = true;
    unawaited(detener());
    unawaited(_audioOut.dispose());
    unawaited(_audioIn.dispose());
    unawaited(_video.dispose());
    _alertas.close();
    super.dispose();
  }
}

/// Respuestas de prueba mientras el backend no existe (solo para el hito H0).
class _StubTools {
  static const norma = <String, Object?>{
    'encontrado': true,
    'resultados': [
      {
        'codigo': 'RNE EM.010',
        'titulo': 'Instalaciones eléctricas interiores',
        'pasaje': 'TEXTO DE PRUEBA. Todavía no hay RAG conectado: di al usuario que esto es una prueba.',
        'fuente': 'Prueba local de Argos',
      },
    ],
  };
  static const riesgo = <String, Object?>{
    'disponible': false,
    'nota': 'Prueba local: todavía no hay datos del MTPE conectados.',
  };
}
