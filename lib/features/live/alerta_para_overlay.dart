import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/argos_colors.dart';
import '../../core/theme/argos_theme.dart';
import '../../services/live_service.dart';

/// Alerta "¡PARA!" (P0 · Sección 6 y Sección 8 Dev 4):
/// - Capa roja (`#C0281E`) a pantalla completa con 90% de opacidad.
/// - Texto "¡PARA!" de 64 sp legible a un metro.
/// - Vibración activa al mostrarse.
/// - Se cierra únicamente con un botón grande (>= 64 dp): "Ya lo corregí".
class AlertaParaOverlay extends StatefulWidget {
  final AlertaPeligroEvent alerta;
  final VoidCallback onCorregido;

  const AlertaParaOverlay({
    super.key,
    required this.alerta,
    required this.onCorregido,
  });

  @override
  State<AlertaParaOverlay> createState() => _AlertaParaOverlayState();
}

class _AlertaParaOverlayState extends State<AlertaParaOverlay> {
  Timer? _vibrationTimer;

  @override
  void initState() {
    super.initState();
    _triggerAlertVibration();
  }

  void _triggerAlertVibration() {
    HapticFeedback.heavyImpact();
    _vibrationTimer = Timer.periodic(const Duration(milliseconds: 650), (t) {
      if (!mounted || t.tick > 4) {
        t.cancel();
        return;
      }
      HapticFeedback.heavyImpact();
    });
  }

  @override
  void dispose() {
    _vibrationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      // Capa roja a pantalla completa con 90% de opacidad (Sección 6)
      color: ArgosColors.semaforoRojo.withValues(alpha: 0.90),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Chip superior indicando el origen (Vigía / Modelo Live)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: ArgosColors.semaforoCarcasa,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.dangerous_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.alerta.origen == 'vigia'
                          ? 'VIGÍA DE SEGURIDAD · PELIGRO DETECTADO'
                          : 'GEMINI LIVE · PELIGRO DETECTADO',
                      style: const TextStyle(
                        fontFamily: ArgosTheme.fontMono,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              // Bloque central con ícono octágono y "¡PARA!" de 64 sp
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.pan_tool_rounded,
                      color: Colors.white,
                      size: 72,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    '¡PARA!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: ArgosTheme.fontHeading,
                      fontWeight: FontWeight.w800,
                      fontSize: 64, // 64 sp exactos según Sección 6
                      height: 1.05,
                      letterSpacing: 1.5,
                      color: ArgosColors.semaforoRojoTexto,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.alerta.motivo,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: ArgosTheme.fontHeading,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: ArgosColors.semaforoRojoTexto,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: ArgosColors.semaforoCarcasa.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Retira la mano de los cables y baja primero la llave térmica del circuito en el tablero (Norma RNE EM.010).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: ArgosTheme.fontBody,
                        fontWeight: FontWeight.w500,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              // Botón grande (>= 64 dp) "Ya lo corregí"
              SizedBox(
                width: double.infinity,
                height: 68, // Mínimo 64 dp en Modo en Vivo
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: ArgosColors.semaforoCarcasa,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: widget.onCorregido,
                  icon: const Icon(Icons.check_circle_rounded, size: 28),
                  label: const Text(
                    'Ya lo corregí',
                    style: TextStyle(
                      fontFamily: ArgosTheme.fontHeading,
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
