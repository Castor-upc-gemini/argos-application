// Pantalla de prueba de Dev 1 para el hito H0. NO es la UI final (esa es de Dev 4).
// Se corre sin tocar lib/main.dart:
//   flutter run -t lib/dev/live_debug_main.dart
//   (con backend) flutter run -t lib/dev/live_debug_main.dart --dart-define=API_BASE_URL=https://xxxx.ngrok-free.app --dart-define=ARGOS_API_KEY=clave
import 'dart:async';

import 'package:camera/camera.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';
import '../services/live/argos_live_config.dart';
import '../services/live/live_service.dart';
import '../services/live/vigia_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: LiveDebugPage()));
}

class LiveDebugPage extends StatefulWidget {
  const LiveDebugPage({super.key});
  @override
  State<LiveDebugPage> createState() => _LiveDebugPageState();
}

class _LiveDebugPageState extends State<LiveDebugPage> {
  final live = LiveService();
  late final vigia = VigiaService(live);
  StreamSubscription<AlertaPeligro>? _alertaSub;
  AlertaPeligro? alerta;

  @override
  void initState() {
    super.initState();
    live.prepararCamara();
    _alertaSub = live.alertas.listen((a) => setState(() => alerta = a));
  }

  @override
  void dispose() {
    _alertaSub?.cancel();
    vigia.detener();
    live.dispose();
    super.dispose();
  }

  Future<void> _alternar() async {
    if (live.estado == EstadoLive.enVivo) {
      vigia.detener();
      await live.detener();
    } else {
      await live.iniciar(tarea: 'cambiar tomacorriente');
      if (live.estado == EstadoLive.enVivo) vigia.iniciar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: live,
      builder: (context, _) {
        final cam = live.camara;
        final enVivo = live.estado == EstadoLive.enVivo;
        return Scaffold(
          backgroundColor: const Color(0xFF2D3033),
          body: Stack(
            children: [
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Estado: ${live.estado.name}  ·  modelo: ${ArgosLiveConfig.modelo}\n'
                        'Backend: ${live.usaBackend ? "sí" : "no (tools de prueba)"}  ·  Vigía: ${vigia.disponible ? "activo" : "apagado"}'
                        '${live.error != null ? "\nError: ${live.error}" : ""}',
                        style: const TextStyle(color: Color(0xFFEEF2F3), fontSize: 13),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: cam != null && cam.value.isInitialized
                          ? ClipRect(child: Center(child: CameraPreview(cam)))
                          : const Center(child: CircularProgressIndicator()),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Argos: ${live.transcripcionArgos}',
                              style: const TextStyle(color: Color(0xFFEEF2F3), fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('Tú: ${live.transcripcionUsuario}',
                              style: const TextStyle(color: Color(0xFFB5C2C6), fontSize: 14)),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          for (final l in live.log)
                            Text(l, style: const TextStyle(color: Color(0xFFB5C2C6), fontSize: 11, fontFamily: 'monospace')),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: SizedBox(
                        height: 64,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFD4DDE1),
                            foregroundColor: const Color(0xFF1F2326),
                          ),
                          onPressed: live.estado == EstadoLive.conectando ? null : _alternar,
                          child: Text(enVivo ? 'Terminar sesión' : 'Iniciar Modo en Vivo',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (alerta != null)
                Positioned.fill(
                  child: Container(
                    color: const Color(0xE6C0281E),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('¡PARA!',
                            style: TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        Text(alerta!.motivo,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 20)),
                        Text('(${alerta!.origen})', style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 64,
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFFC0281E),
                            ),
                            onPressed: () => setState(() => alerta = null),
                            child: const Text('Ya lo corregí',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
