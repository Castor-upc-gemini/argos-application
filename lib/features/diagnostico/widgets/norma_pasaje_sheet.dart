import 'package:flutter/material.dart';
import '../../../core/api/models/diagnostico_model.dart';
import '../../../core/theme/argos_theme.dart';

/// Hoja inferior "Ver pasaje citado" (Sección 6 y 8 P1):
/// Muestra el pasaje literal recuperado por File Search del RNE y su fuente oficial.
class NormaPasajeSheet extends StatelessWidget {
  final NormaCitada norma;

  const NormaPasajeSheet({
    super.key,
    required this.norma,
  });

  static Future<void> show(BuildContext context, NormaCitada norma) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => NormaPasajeSheet(norma: norma),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    return Container(
      decoration: BoxDecoration(
        color: ext.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: ext.border, width: 1.5),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: ext.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: ext.surfaceSecondary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ext.border),
                  ),
                  child: Text(
                    norma.codigo,
                    style: TextStyle(
                      fontFamily: ArgosTheme.fontMono,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: ext.normaCodeColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pasaje literal citado (RAG)',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: ext.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              norma.titulo,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ext.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        color: ext.normaCodeColor,
                        size: 22,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Extracto literal de la norma',
                        style: TextStyle(
                          fontFamily: ArgosTheme.fontHeading,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: ext.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '“${norma.pasaje}”',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ext.surfaceSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ext.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 18,
                    color: ext.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fuente oficial: ${norma.fuente}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: ext.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        if (norma.documento != null)
                          Text(
                            'Documento: ${norma.documento} · Texto oficial (D. Leg. 822, art. 9)',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Entendido'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
