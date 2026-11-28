import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_state_provider.dart';
import '../../core/theme/argos_colors.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import '../../core/widgets/norma_chip.dart';
import '../../services/live_service.dart';
import '../../services/vigia_service.dart';
import '../diagnostico/widgets/norma_pasaje_sheet.dart';
import '../pasaporte/resumen_sesion_screen.dart';
import 'alerta_para_overlay.dart';

/// Pantalla Modo en Vivo (P0 · Sección 6 y Sección 8 Dev 4):
/// - Vista de la cámara a pantalla completa
/// - Badge superior "Cámara Celular" (activa) / "Cámara Casco (Próximamente)" (deshabilitada)
/// - Chip de paso actual y `NormaChip`
/// - Panel inferior oscuro semitransparente con instrucción grande y transcripción debajo
/// - Controles de mínimo 64 dp para uso con guantes
/// - Escucha a `LiveService` y `VigiaService` para mostrar `AlertaParaOverlay`
class LiveScreen extends StatefulWidget {
  final String tareaInicial;

  const LiveScreen({
    super.key,
    this.tareaInicial = 'Cambiar tomacorriente',
  });

  @override
  State<LiveScreen> createState() => _LiveScreenState();
}

class _LiveScreenState extends State<LiveScreen> {
  CameraController? _cameraController;
  bool _camaraInicializada = false;
  late final LiveService _liveService;
  late final VigiaService _vigiaService;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppStateProvider>();
    _liveService = LiveService(apiClient: appState.apiClient);
    _vigiaService = VigiaService(
      apiClient: appState.apiClient,
      liveService: _liveService,
    );
    _inicializarCamaraYSesion(appState);
  }

  Future<void> _inicializarCamaraYSesion(AppStateProvider appState) async {
    await _liveService.iniciarSesion(
      perfil: appState.perfil,
      tarea: widget.tareaInicial,
    );

    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        final backCamera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        );
        final ctrl = CameraController(
          backCamera,
          ResolutionPreset.medium,
          enableAudio: false,
        );
        await ctrl.initialize();
        if (mounted) {
          setState(() {
            _cameraController = ctrl;
            _camaraInicializada = true;
          });
        }
      }
    } catch (_) {
      // Si corre en emulador sin cámara física, muestra el visor simulado del tablero
    }

    if (mounted) {
      _vigiaService.iniciarMonitoreo(
        sesionId: _liveService.sesionId ?? 'ses_01J_DEMO_UPC',
        capturarFrameBase64: _capturarCuadroJpegBase64,
      );
    }
  }

  Future<String?> _capturarCuadroJpegBase64() async {
    final ctrl = _cameraController;
    if (ctrl == null || !ctrl.value.isInitialized || ctrl.value.isTakingPicture) {
      return null;
    }
    try {
      final file = await ctrl.takePicture();
      final bytes = await file.readAsBytes();
      return base64Encode(bytes);
    } catch (_) {
      return null;
    }
  }

  Future<void> _terminarSesion() async {
    _vigiaService.detenerMonitoreo();
    final appState = context.read<AppStateProvider>();
    final resumen = await _liveService.cerrarSesion();
    appState.guardarResumenSesion(resumen);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResumenSesionScreen(resumen: resumen),
      ),
    );
  }

  @override
  void dispose() {
    _vigiaService.dispose();
    _liveService.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_liveService, _vigiaService]),
      builder: (context, _) {
        final alerta = _liveService.alertaActiva;

        return Scaffold(
          backgroundColor: ArgosColors.tormentaBackground,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Vista de cámara a pantalla completa (o visor de respaldo si no hay cámara)
              _buildCameraFullView(),

              // 2. Interfaz superpuesta del Modo en Vivo
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Barra superior: Botón volver + Badge de fuente de cámara
                      _buildTopCameraSourceBar(),
                      const SizedBox(height: 12),

                      // Fila de chips: Paso actual + NormaChip + Estado Vigía
                      _buildStepAndNormaRow(),

                      const Spacer(),

                      // Panel inferior oscuro semitransparente con instrucción grande y transcripción
                      _buildInstructionPanel(),
                      const SizedBox(height: 12),

                      // Controles de mínimo 64 dp para uso con guantes
                      _buildGloveFriendlyControls(),
                      const SizedBox(height: 8),

                      const AvisoLegal(darkOverlay: true),
                    ],
                  ),
                ),
              ),

              // 3. Capa Roja de Alerta "¡PARA!" a pantalla completa (Sección 6)
              if (alerta != null)
                AlertaParaOverlay(
                  alerta: alerta,
                  onCorregido: _liveService.confirmarAlertaCorregida,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCameraFullView() {
    if (_camaraInicializada && _cameraController != null) {
      return FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: _cameraController!.value.previewSize?.height ?? 768,
          height: _cameraController!.value.previewSize?.width ?? 1024,
          child: CameraPreview(_cameraController!),
        ),
      );
    }

    // Visor simulado limpio cuando se prueba en emulador o escritorio
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF1F2326),
            Color(0xFF2D3033),
            Color(0xFF1E2124),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: ArgosColors.tormentaCard.withValues(alpha: 0.45),
                shape: BoxShape.circle,
                border: Border.all(
                  color: ArgosColors.tormentaBorder,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.electrical_services_rounded,
                size: 56,
                color: ArgosColors.tormentaTextPrimary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Visor Tablero de Práctica · 1 fps JPEG (768×768)',
              style: TextStyle(
                fontFamily: ArgosTheme.fontMono,
                fontSize: 12,
                color: ArgosColors.tormentaTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Badge de fuente de cámara (Sección 6):
  /// "Cámara Celular" (activa) / "Cámara Casco" (deshabilitada con "Próximamente").
  Widget _buildTopCameraSourceBar() {
    return Row(
      children: [
        SizedBox(
          width: 48,
          height: 48,
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xCC1E2124),
              foregroundColor: ArgosColors.tormentaTextPrimary,
            ),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xDD1E2124),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: ArgosColors.tormentaBorder),
            ),
            child: Row(
              children: [
                // Cámara Celular (Activa)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: ArgosColors.tormentaCard,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.smartphone_rounded,
                          size: 16,
                          color: ArgosColors.tormentaTextPrimary,
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Cámara Celular',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: ArgosTheme.fontHeading,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: ArgosColors.tormentaTextPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Cámara Casco (Solo visual, deshabilitada con etiqueta "Próximamente")
                Expanded(
                  child: Opacity(
                    opacity: 0.55,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.engineering_rounded,
                                size: 14,
                                color: ArgosColors.tormentaTextSecondary,
                              ),
                              SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Cámara Casco',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: ArgosTheme.fontHeading,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                    color: ArgosColors.tormentaTextSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Próximamente',
                            style: TextStyle(
                              fontFamily: ArgosTheme.fontMono,
                              fontSize: 9,
                              color: ArgosColors.tormentaTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepAndNormaRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Chip del paso actual
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xDD1E2124),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ArgosColors.tormentaBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.playlist_add_check_circle_rounded,
                size: 18,
                color: ArgosColors.tormentaCtaBg,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Paso ${_liveService.pasoActualNumero}: ${_liveService.pasoActualTitulo}',
                  style: const TextStyle(
                    fontFamily: ArgosTheme.fontHeading,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: ArgosColors.tormentaTextPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        // NormaChip clickeable para ver el pasaje literal
        if (_liveService.normaActiva != null)
          NormaChip(
            codigo: _liveService.normaActiva!.codigo,
            normaCompleta: _liveService.normaActiva,
            darkOverlay: true,
            onTap: () => NormaPasajeSheet.show(
              context,
              _liveService.normaActiva!,
            ),
          ),
      ],
    );
  }

  /// En el Modo en Vivo, la instrucción actual va en texto grande sobre un
  /// panel oscuro semitransparente, con la transcripción debajo (Sección 6).
  Widget _buildInstructionPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xE01E2124),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ArgosColors.tormentaBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.graphic_eq_rounded,
                    color: ArgosColors.tormentaCtaBg,
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'INSTRUCCIÓN EN TIEMPO REAL',
                    style: TextStyle(
                      fontFamily: ArgosTheme.fontMono,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                      color: ArgosColors.tormentaTextSecondary,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _liveService.avanzarPasoGuionDemo,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: ArgosColors.tormentaSurfaceSecondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Siguiente paso demo ▶',
                    style: TextStyle(
                      fontFamily: ArgosTheme.fontMono,
                      fontSize: 11,
                      color: ArgosColors.tormentaCtaBg,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Instrucción actual en texto grande
          Text(
            _liveService.instruccionActual,
            style: const TextStyle(
              fontFamily: ArgosTheme.fontHeading,
              fontWeight: FontWeight.w700,
              fontSize: 19,
              color: ArgosColors.tormentaTextPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 10),
          const Divider(color: ArgosColors.tormentaBorder, height: 1),
          const SizedBox(height: 8),
          // Transcripción debajo
          Text(
            _liveService.transcripcion,
            style: const TextStyle(
              fontFamily: ArgosTheme.fontBody,
              fontSize: 13,
              color: ArgosColors.tormentaTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Controles en Modo en Vivo de mínimo 64 dp para uso con guantes (Sección 6).
  Widget _buildGloveFriendlyControls() {
    return Row(
      children: [
        // 1. Botón Micrófono (64x64 dp mínimo)
        SizedBox(
          width: 68,
          height: 68,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: _liveService.microfonoActivo
                  ? ArgosColors.tormentaCard
                  : ArgosColors.tormentaSurfaceSecondary,
              foregroundColor: ArgosColors.tormentaTextPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(
                  color: ArgosColors.tormentaBorder,
                  width: 1.5,
                ),
              ),
            ),
            onPressed: _liveService.toggleMicrofono,
            child: Icon(
              _liveService.microfonoActivo
                  ? Icons.mic_rounded
                  : Icons.mic_off_rounded,
              size: 30,
            ),
          ),
        ),
        const SizedBox(width: 10),

        // 2. Botón Vigía / Simular "¡PARA!" (64 dp de altura) para respaldar el H3/Demo
        SizedBox(
          width: 68,
          height: 68,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.zero,
              backgroundColor: ArgosColors.semaforoRojo,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            onPressed: _vigiaService.simularPeligroVigia,
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.pan_tool_rounded, size: 24),
                SizedBox(height: 2),
                Text(
                  '¡PARA!',
                  style: TextStyle(
                    fontFamily: ArgosTheme.fontMono,
                    fontWeight: FontWeight.w700,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),

        // 3. Botón principal "Terminé" (>= 64 dp de altura)
        Expanded(
          child: SizedBox(
            height: 68,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: ArgosColors.tormentaCtaBg,
                foregroundColor: ArgosColors.tormentaCtaText,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: _terminarSesion,
              icon: const Icon(Icons.check_circle_outline_rounded, size: 26),
              label: const Text(
                'Terminé el trabajo',
                style: TextStyle(
                  fontFamily: ArgosTheme.fontHeading,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
