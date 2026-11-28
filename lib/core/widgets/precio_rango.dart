import 'package:flutter/material.dart';
import '../theme/argos_theme.dart';

/// Muestra un rango de precios en soles (`S/ 35 – 60`) usando `JetBrains Mono` (Sección 6).
class PrecioRango extends StatelessWidget {
  final num min;
  final num max;
  final String moneda;
  final bool large;

  const PrecioRango({
    super.key,
    required this.min,
    required this.max,
    this.moneda = 'PEN',
    this.large = false,
  });

  String get _simbolo => moneda.toUpperCase() == 'PEN' ? 'S/' : moneda;

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    return Text(
      '$_simbolo ${min.toStringAsFixed(0)} – ${max.toStringAsFixed(0)}',
      style: TextStyle(
        fontFamily: ArgosTheme.fontMono,
        fontWeight: FontWeight.w600,
        fontSize: large ? 22 : 14,
        color: ext.textPrimary,
      ),
    );
  }
}
