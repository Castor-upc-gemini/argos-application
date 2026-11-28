import 'package:flutter/material.dart';
import '../api/models/diagnostico_model.dart';
import '../theme/argos_theme.dart';

/// Chip de norma peruana (ej. `RNE EM.010`) en tipografía monoespaciada JetBrains Mono.
/// Al tocarse puede abrir la hoja inferior con el pasaje literal y su fuente.
class NormaChip extends StatelessWidget {
  final String codigo;
  final NormaCitada? normaCompleta;
  final VoidCallback? onTap;
  final bool darkOverlay;

  const NormaChip({
    super.key,
    required this.codigo,
    this.normaCompleta,
    this.onTap,
    this.darkOverlay = false,
  });

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final bgColor = darkOverlay
        ? const Color(0xDD1E2124)
        : ext.surfaceSecondary;
    final borderColor = darkOverlay
        ? const Color(0xFF4A6264)
        : ext.border;
    final textColor = darkOverlay
        ? const Color(0xFFD4DDE1)
        : ext.normaCodeColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 38),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.menu_book_rounded,
                size: 16,
                color: textColor,
              ),
              const SizedBox(width: 6),
              Text(
                codigo,
                style: TextStyle(
                  fontFamily: ArgosTheme.fontMono,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: textColor,
                  letterSpacing: 0.3,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.open_in_new_rounded,
                  size: 14,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
