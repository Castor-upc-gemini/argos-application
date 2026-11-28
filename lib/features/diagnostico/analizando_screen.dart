import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/models/diagnostico_model.dart';
import '../../core/config/app_state_provider.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import 'resultado_diagnostico_screen.dart';

/// Pantalla Analizando (P0 · Sección 6 y Sección 8 Dev 4):
/// Lista de pasos animados mientras el backend ADK evalúa:
/// 1. Identificando problema
/// 2. Consultando norma RNE
/// 3. Evaluando riesgo y reglas de seguridad
/// 4. Calculando materiales y presupuesto
class AnalizandoScreen extends StatefulWidget {
  final String? filePath;
  final String tipoMedia;
  final String perfil;
  final String? categoria;
  final String? descripcion;
  final NivelSemaforo mockVariante;

  const AnalizandoScreen({
    super.key,
    this.filePath,
    required this.tipoMedia,
    required this.perfil,
    this.categoria,
    this.descripcion,
    required this.mockVariante,
  });

  @override
  State<AnalizandoScreen> createState() => _AnalizandoScreenState();
}

class _AnalizandoScreenState extends State<AnalizandoScreen> {
  int _pasoActual = 0;
  Timer? _stepTimer;
  String? _errorMsg;

  static const List<Map<String, String>> _pasos = [
    {
      'titulo': 'Identificando instalación y componentes',
      'subtitulo': 'Gemini Flash multimodal analizando imagen/video/audio...',
    },
    {
      'titulo': 'Consultando norma técnica peruana (RNE)',
      'subtitulo': 'Buscando pasajes literales en EM.010, IS.010 y E.070...',
    },
    {
      'titulo': 'Evaluando riesgo y reglas de seguridad',
      'subtitulo': 'Verificando historial MTPE y banderas de semáforo rojo...',
    },
    {
      'titulo': 'Calculando materiales y presupuesto en soles',
      'subtitulo': 'Consultando precios referenciales con fuentes (PEN)...',
    },
  ];

  @override
  void initState() {
    super.initState();
    _stepTimer = Timer.periodic(const Duration(milliseconds: 520), (timer) {
      if (!mounted) return;
      if (_pasoActual < _pasos.length - 1) {
        setState(() => _pasoActual++);
      }
    });
    _ejecutarDiagnostico();
  }

  @override
  void dispose() {
    _stepTimer?.cancel();
    super.dispose();
  }

  Future<void> _ejecutarDiagnostico() async {
    final appState = context.read<AppStateProvider>();
    try {
      final resultado = await appState.apiClient.crearDiagnostico(
        filePath: widget.filePath,
        tipoMedia: widget.tipoMedia,
        perfil: widget.perfil,
        categoria: widget.categoria,
        descripcion: widget.descripcion,
        mockVariante: widget.mockVariante,
      );
      if (!mounted) return;
      appState.guardarDiagnostico(resultado);
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ResultadoDiagnosticoScreen(diagnostico: resultado),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMsg = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analizando con Argos'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orquestando agentes ADK...',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Evaluando la evidencia para darte un diagnóstico seguro y normado.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ext.textSecondary,
                    ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView.separated(
                  itemCount: _pasos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final completado = index < _pasoActual;
                    final activo = index == _pasoActual;
                    final item = _pasos[index];

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: activo ? ext.card : ext.surfaceSecondary,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: activo ? ext.ctaBackground : ext.border,
                          width: activo ? 1.8 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 32,
                            height: 32,
                            child: completado
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: ext.textPrimary,
                                    size: 26,
                                  )
                                : activo
                                    ? Padding(
                                        padding: const EdgeInsets.all(4),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.6,
                                          color: ext.textPrimary,
                                        ),
                                      )
                                    : Icon(
                                        Icons.radio_button_unchecked_rounded,
                                        color: ext.textSecondary,
                                        size: 24,
                                      ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['titulo']!,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: (completado || activo)
                                            ? ext.textPrimary
                                            : ext.textSecondary,
                                      ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item['subtitulo']!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (_errorMsg != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ext.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ext.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Error al conectar con el backend: $_errorMsg',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          context.read<AppStateProvider>().setUseMock(true);
                          _ejecutarDiagnostico();
                        },
                        child: const Text('Continuar con respuesta de respaldo (Mock)'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              const AvisoLegal(),
            ],
          ),
        ),
      ),
    );
  }
}
