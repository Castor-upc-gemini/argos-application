import 'package:flutter/material.dart';
import '../api/models/diagnostico_model.dart';
import '../theme/argos_colors.dart';
import '../theme/argos_theme.dart';

/// Semáforo de seguridad INMUTABLE (Sección 6 de plan.md).
/// - Mismos colores en ambos temas.
/// - Siempre va con ícono y texto, nunca solo color.
/// - Carcasa `#1E2124` con tres luces; las apagadas van en `#3B3F45`.
class SemaforoBadge extends StatelessWidget {
  final NivelSemaforo nivel;
  final String? motivo;
  final String? forzadoPorRegla;
  final bool compact;

  const SemaforoBadge({
    super.key,
    required this.nivel,
    this.motivo,
    this.forzadoPorRegla,
    this.compact = false,
  });

  Color get _bgColor {
    switch (nivel) {
      case NivelSemaforo.verde:
        return ArgosColors.semaforoVerde;
      case NivelSemaforo.amarillo:
        return ArgosColors.semaforoAmarillo;
      case NivelSemaforo.rojo:
        return ArgosColors.semaforoRojo;
    }
  }

  Color get _textColor {
    switch (nivel) {
      case NivelSemaforo.verde:
        return ArgosColors.semaforoVerdeTexto;
      case NivelSemaforo.amarillo:
        return ArgosColors.semaforoAmarilloTexto;
      case NivelSemaforo.rojo:
        return ArgosColors.semaforoRojoTexto;
    }
  }

  IconData get _icon {
    switch (nivel) {
      case NivelSemaforo.verde:
        return Icons.check_circle_rounded; // Check
      case NivelSemaforo.amarillo:
        return Icons.warning_amber_rounded; // Triángulo
      case NivelSemaforo.rojo:
        return Icons.dangerous_rounded; // Octágono
    }
  }

  String get _etiquetaOficial {
    switch (nivel) {
      case NivelSemaforo.verde:
        return 'Verde · Hazlo tú con guía';
      case NivelSemaforo.amarillo:
        return 'Amarillo · Con cuidado y EPP';
      case NivelSemaforo.rojo:
        return 'Rojo · Llama a un maestro';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTrafficLights(size: 10, spacing: 4),
            const SizedBox(width: 8),
            Icon(_icon, color: _textColor, size: 18),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _etiquetaOficial,
                style: TextStyle(
                  fontFamily: ArgosTheme.fontHeading,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: _textColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: ArgosColors.semaforoCarcasa,
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Carcasa visual #1E2124 con las 3 luces (#3B3F45 apagadas)
              _buildTrafficLights(size: 16, spacing: 6),
              const SizedBox(width: 14),
              Icon(_icon, color: _textColor, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _etiquetaOficial,
                      style: TextStyle(
                        fontFamily: ArgosTheme.fontHeading,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        color: _textColor,
                      ),
                    ),
                    if (forzadoPorRegla != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ArgosColors.semaforoCarcasa,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'REGLA DE SEGURIDAD ACTIVA · ${forzadoPorRegla!.toUpperCase()}',
                          style: const TextStyle(
                            fontFamily: ArgosTheme.fontMono,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (motivo != null && motivo!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              motivo!,
              style: TextStyle(
                fontFamily: ArgosTheme.fontBody,
                fontWeight: FontWeight.w500,
                fontSize: 14,
                color: _textColor,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrafficLights({required double size, required double spacing}) {
    final isRojo = nivel == NivelSemaforo.rojo;
    final isAmarillo = nivel == NivelSemaforo.amarillo;
    final isVerde = nivel == NivelSemaforo.verde;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing + 2,
        vertical: spacing,
      ),
      decoration: BoxDecoration(
        color: ArgosColors.semaforoCarcasa,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _lightDot(
            size: size,
            color: isRojo
                ? ArgosColors.semaforoRojo
                : ArgosColors.semaforoLuzApagada,
            active: isRojo,
          ),
          SizedBox(width: spacing),
          _lightDot(
            size: size,
            color: isAmarillo
                ? ArgosColors.semaforoAmarillo
                : ArgosColors.semaforoLuzApagada,
            active: isAmarillo,
          ),
          SizedBox(width: spacing),
          _lightDot(
            size: size,
            color: isVerde
                ? ArgosColors.semaforoVerde
                : ArgosColors.semaforoLuzApagada,
            active: isVerde,
          ),
        ],
      ),
    );
  }

  Widget _lightDot({
    required double size,
    required Color color,
    required bool active,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: active
            ? Border.all(color: Colors.white.withValues(alpha: 0.85), width: 1.5)
            : null,
      ),
    );
  }
}
