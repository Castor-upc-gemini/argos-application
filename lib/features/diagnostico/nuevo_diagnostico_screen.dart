import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import '../../core/api/models/diagnostico_model.dart';
import '../../core/config/app_state_provider.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import 'analizando_screen.dart';

/// Pantalla Nuevo Diagnóstico (P0 · Sección 7.5 y Sección 8 Dev 4):
/// - Captura/selección de foto, video (máx. 30 s) o audio (`image_picker`, `record`)
/// - Selector opcional de categoría (`electricidad`, `gasfiteria`, `albanileria`)
/// - Descripción opcional
/// - Selector rápido de escenario en modo Mock (Amarillo, Rojo, Verde)
class NuevoDiagnosticoScreen extends StatefulWidget {
  const NuevoDiagnosticoScreen({super.key});

  @override
  State<NuevoDiagnosticoScreen> createState() => _NuevoDiagnosticoScreenState();
}

class _NuevoDiagnosticoScreenState extends State<NuevoDiagnosticoScreen> {
  final ImagePicker _picker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final TextEditingController _descripcionCtrl = TextEditingController();

  String _tipoMedia = 'foto'; // 'foto' | 'video' | 'audio'
  String? _mediaPath;
  String? _mediaLabel;
  bool _grabandoAudio = false;
  String _categoria = 'electricidad';
  NivelSemaforo _mockVariante = NivelSemaforo.amarillo;

  @override
  void dispose() {
    _descripcionCtrl.dispose();
    _audioRecorder.dispose();
    super.dispose();
  }

  Future<void> _capturarFoto(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file != null && mounted) {
        setState(() {
          _tipoMedia = 'foto';
          _mediaPath = file.path;
          _mediaLabel = 'Foto seleccionada: ${file.name}';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tipoMedia = 'foto';
        _mediaLabel = 'Foto de demostración lista (cámara simulada)';
      });
    }
  }

  Future<void> _capturarVideo() async {
    try {
      final file = await _picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 30),
      );
      if (file != null && mounted) {
        setState(() {
          _tipoMedia = 'video';
          _mediaPath = file.path;
          _mediaLabel = 'Video corto (máx. 30 s): ${file.name}';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _tipoMedia = 'video';
        _mediaLabel = 'Video corto de demostración listo (15 s)';
      });
    }
  }

  Future<void> _toggleGrabarAudio() async {
    try {
      if (_grabandoAudio) {
        final path = await _audioRecorder.stop();
        if (!mounted) return;
        setState(() {
          _grabandoAudio = false;
          _tipoMedia = 'audio';
          _mediaPath = path;
          _mediaLabel = 'Audio grabado listo para enviar';
        });
      } else {
        final hasPerm = await _audioRecorder.hasPermission();
        if (hasPerm) {
          await _audioRecorder.start(
            const RecordConfig(encoder: AudioEncoder.aacLc),
            path: 'argos_nota_voz.m4a',
          );
          if (!mounted) return;
          setState(() {
            _grabandoAudio = true;
            _tipoMedia = 'audio';
            _mediaLabel = 'Grabando explicación por voz...';
          });
        } else {
          setState(() {
            _tipoMedia = 'audio';
            _mediaLabel = 'Nota de voz de demostración lista (audio/m4a)';
          });
        }
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _grabandoAudio = false;
        _tipoMedia = 'audio';
        _mediaLabel = 'Nota de voz de demostración lista (audio/m4a)';
      });
    }
  }

  void _iniciarAnalisis(AppStateProvider appState) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnalizandoScreen(
          filePath: _mediaPath,
          tipoMedia: _tipoMedia,
          perfil: appState.perfil,
          categoria: _categoria,
          descripcion: _descripcionCtrl.text.trim(),
          mockVariante: _mockVariante,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final appState = context.watch<AppStateProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo diagnóstico'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Muestra o describe el problema',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Argos evalúa el riesgo con el semáforo de seguridad, consulta la norma RNE y arma el presupuesto en soles.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ext.textSecondary,
                    ),
              ),
              const SizedBox(height: 18),

              // Botones de captura multimodal: Foto, Video corto, Audio (mínimo 48 dp)
              Text(
                '1. Captura multimedia (Foto, Video o Audio)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MediaOptionButton(
                      selected: _tipoMedia == 'foto',
                      icon: Icons.camera_alt_rounded,
                      label: 'Foto',
                      subtitle: 'Cámara / Galería',
                      onTap: () => _capturarFoto(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MediaOptionButton(
                      selected: _tipoMedia == 'video',
                      icon: Icons.videocam_rounded,
                      label: 'Video',
                      subtitle: 'Máx. 30 s',
                      onTap: _capturarVideo,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MediaOptionButton(
                      selected: _tipoMedia == 'audio',
                      icon: _grabandoAudio
                          ? Icons.stop_circle_rounded
                          : Icons.mic_rounded,
                      label: _grabandoAudio ? 'Detener' : 'Audio',
                      subtitle: 'Nota de voz',
                      onTap: _toggleGrabarAudio,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _capturarFoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Elegir foto de galería'),
                    ),
                  ),
                ],
              ),
              if (_mediaLabel != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ext.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ext.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: ext.textPrimary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _mediaLabel!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // Selector de especialidad / categoría
              Text(
                '2. Especialidad (opcional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _CategoriaChip(
                    label: 'Electricidad (EM.010)',
                    value: 'electricidad',
                    groupValue: _categoria,
                    icon: Icons.bolt_rounded,
                    onSelected: (v) => setState(() => _categoria = v),
                  ),
                  _CategoriaChip(
                    label: 'Gasfitería (IS.010)',
                    value: 'gasfiteria',
                    groupValue: _categoria,
                    icon: Icons.plumbing_rounded,
                    onSelected: (v) => setState(() => _categoria = v),
                  ),
                  _CategoriaChip(
                    label: 'Albañilería (E.070)',
                    value: 'albanileria',
                    groupValue: _categoria,
                    icon: Icons.foundation_rounded,
                    onSelected: (v) => setState(() => _categoria = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Descripción opcional
              Text(
                '3. ¿Qué necesitas hacer o qué observas? (opcional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descripcionCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText:
                      'Ej. Quiero cambiar este tomacorriente que chispea y ponerle línea a tierra...',
                ),
              ),
              const SizedBox(height: 20),

              // Selector de variante de prueba rápida cuando USE_MOCK=true
              if (appState.useMock) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ext.surfaceSecondary,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ext.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.science_rounded,
                            size: 18,
                            color: ext.textPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Escenario de demostración (USE_MOCK=true)',
                            style: TextStyle(
                              fontFamily: ArgosTheme.fontHeading,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: ext.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Amarillo · Tomacorriente'),
                            selected: _mockVariante == NivelSemaforo.amarillo,
                            onSelected: (_) => setState(
                              () => _mockVariante = NivelSemaforo.amarillo,
                            ),
                          ),
                          ChoiceChip(
                            label: const Text('Rojo · Tablero General (Bloquea Live)'),
                            selected: _mockVariante == NivelSemaforo.rojo,
                            onSelected: (_) => setState(
                              () => _mockVariante = NivelSemaforo.rojo,
                            ),
                          ),
                          ChoiceChip(
                            label: const Text('Verde · Placa simple'),
                            selected: _mockVariante == NivelSemaforo.verde,
                            onSelected: (_) => setState(
                              () => _mockVariante = NivelSemaforo.verde,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // CTA Analizar
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () => _iniciarAnalisis(appState),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 22),
                  label: const Text('Analizar y presupuestar con Argos'),
                ),
              ),
              const SizedBox(height: 18),
              const AvisoLegal(),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaOptionButton extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _MediaOptionButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    return Material(
      color: selected ? ext.card : ext.surfaceSecondary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? ext.ctaBackground : ext.border,
              width: selected ? 2 : 1.2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: ext.textPrimary, size: 26),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: ArgosTheme.fontHeading,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: ext.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: ArgosTheme.fontBody,
                  fontSize: 11,
                  color: ext.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriaChip extends StatelessWidget {
  final String label;
  final String value;
  final String groupValue;
  final IconData icon;
  final ValueChanged<String> onSelected;

  const _CategoriaChip({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.icon,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final isSelected = value == groupValue;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onSelected(value),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? ext.card : ext.surfaceSecondary,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? ext.ctaBackground : ext.border,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: ext.textPrimary),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: ArgosTheme.fontHeading,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
                color: ext.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
