import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../theme/argos_theme.dart';

/// Regla de seguridad #3 (Sección 4 de plan.md):
/// Aviso visible en todas las pantallas principales:
/// "Herramienta de apoyo. No reemplaza a un profesional certificado."
class AvisoLegal extends StatelessWidget {
  final String? textoPersonalizado;
  final bool darkOverlay;

  const AvisoLegal({
    super.key,
    this.textoPersonalizado,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final bgColor = darkOverlay
        ? const Color(0xCC1E2124)
        : ext.surfaceSecondary;
    final borderColor = darkOverlay
        ? const Color(0xFF4A6264)
        : ext.border;
    final textColor = darkOverlay
        ? const Color(0xFFB5C2C6)
        : ext.textSecondary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.shield_outlined,
            size: 18,
            color: textColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              textoPersonalizado ?? AppConfig.avisoLegalOficial,
              style: TextStyle(
                fontFamily: ArgosTheme.fontBody,
                fontWeight: FontWeight.w500,
                fontSize: 12,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
