import 'package:flutter/material.dart';
import '../../core/api/models/sesion_model.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import '../../core/widgets/norma_chip.dart';
import 'pasaporte_screen.dart';

/// Pantalla Resumen de Sesión (P1 · Sección 7.2 y Sección 8 Dev 4):
/// Muestra los pasos registrados, normas RNE aplicadas y alertas atendidas
/// al finalizar una sesión de Modo en Vivo.
class ResumenSesionScreen extends StatelessWidget {
  final CerrarSesionResponse resumen;

  const ResumenSesionScreen({
    super.key,
    required this.resumen,
  });

  String _formatDuration(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins}m ${secs}s';
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumen de sesión'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera de trabajo completado
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: ext.surfaceSecondary,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: ext.border),
                            ),
                            child: Icon(
                              Icons.task_alt_rounded,
                              color: ext.textPrimary,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Trabajo guiado registrado',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  'Duración: ${_formatDuration(resumen.duracionS)} · ID: ${resumen.sesionId}',
                                  style: TextStyle(
                                    fontFamily: ArgosTheme.fontMono,
                                    fontSize: 11,
                                    color: ext.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        resumen.resumen,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: resumen.normas
                            .map((codigo) => NormaChip(codigo: codigo))
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Pasos verificados durante la sesión
              Text(
                'Pasos cumplidos (${resumen.pasos.length})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              ...resumen.pasos.map(
                (paso) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: ext.surfaceSecondary,
                              shape: BoxShape.circle,
                              border: Border.all(color: ext.border),
                            ),
                            child: Text(
                              '${paso.numero}',
                              style: TextStyle(
                                fontFamily: ArgosTheme.fontMono,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: ext.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  paso.descripcion,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                if (paso.normaCodigo != null) ...[
                                  const SizedBox(height: 6),
                                  NormaChip(codigo: paso.normaCodigo!),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Alertas de seguridad atendidas
              if (resumen.alertas.isNotEmpty) ...[
                Text(
                  'Alertas de seguridad atendidas (${resumen.alertas.length})',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...resumen.alertas.map(
                  (alerta) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Icon(
                            Icons.shield_rounded,
                            color: ext.textPrimary,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  alerta.motivo,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                Text(
                                  'Detectado por: ${alerta.origen.toUpperCase()} · Corregido en obra',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
              ],

              // CTA para ver el Pasaporte del Maestro (P1)
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => const PasaporteScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.workspace_premium_rounded, size: 22),
                  label: const Text('Ver en Pasaporte del Maestro (MTPE)'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Volver al inicio'),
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
