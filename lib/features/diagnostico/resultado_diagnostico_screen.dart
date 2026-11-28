import 'package:flutter/material.dart';
import '../../core/api/models/diagnostico_model.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import '../../core/widgets/norma_chip.dart';
import '../../core/widgets/precio_rango.dart';
import '../../core/widgets/semaforo_badge.dart';
import '../live/live_screen.dart';
import '../maestros/maestros_screen.dart';
import 'widgets/norma_pasaje_sheet.dart';

/// Pantalla Resultado de Diagnóstico (P0 · Sección 4, 6, 7.5 y 8 Dev 4):
/// - Semáforo inmutable (Verde, Amarillo o Rojo)
/// - Problema detectado
/// - EPP requerido
/// - Normas RNE citadas (abre hoja inferior con pasaje literal)
/// - Lista de materiales y presupuesto total en soles (`PEN`)
/// - Regla de seguridad #2: Con semáforo ROJO se bloquea el Modo en Vivo
///   y el botón principal pasa a ser "Llamar a un maestro".
class ResultadoDiagnosticoScreen extends StatelessWidget {
  final DiagnosticoResponse diagnostico;

  const ResultadoDiagnosticoScreen({
    super.key,
    required this.diagnostico,
  });

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final esRojo = diagnostico.bloqueaModoEnVivo;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado del diagnóstico'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '${diagnostico.latenciaMs} ms',
                style: TextStyle(
                  fontFamily: ArgosTheme.fontMono,
                  fontSize: 12,
                  color: ext.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Semáforo de seguridad inmutable
              SemaforoBadge(
                nivel: diagnostico.nivelEfectivo,
                motivo: diagnostico.semaforo.motivo,
                forzadoPorRegla: diagnostico.semaforo.forzadoPorRegla,
              ),
              const SizedBox(height: 18),

              // 2. Problema detectado
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ext.surfaceSecondary,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: ext.border),
                            ),
                            child: Text(
                              diagnostico.problema.categoria.toUpperCase(),
                              style: TextStyle(
                                fontFamily: ArgosTheme.fontMono,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                                color: ext.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        diagnostico.problema.titulo,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        diagnostico.problema.descripcion,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: ext.textSecondary,
                              height: 1.4,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 3. Acciones principales según Regla de Seguridad #2
              _buildSafetyActionSection(context, esRojo),
              const SizedBox(height: 20),

              // 4. EPP Requerido
              Text(
                'EPP (Equipo de Protección Personal)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: diagnostico.epp
                    .map(
                      (item) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: ext.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: ext.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.health_and_safety_outlined,
                              size: 18,
                              color: ext.textPrimary,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                item,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),

              // 5. Normas técnicas peruanas (RNE) citadas
              Text(
                'Norma Técnica Peruana (RNE)',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              ...diagnostico.normas.map(
                (norma) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              NormaChip(
                                codigo: norma.codigo,
                                normaCompleta: norma,
                                onTap: () => NormaPasajeSheet.show(context, norma),
                              ),
                              TextButton(
                                onPressed: () =>
                                    NormaPasajeSheet.show(context, norma),
                                child: const Text('Ver pasaje citado'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            norma.titulo,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '“${norma.pasaje}”',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: ext.textSecondary,
                                      fontStyle: FontStyle.italic,
                                    ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Fuente: ${norma.fuente}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // 6. Dato estadístico MTPE (si está disponible)
              if (diagnostico.riesgoEstadistico != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ext.surfaceSecondary,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ext.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.bar_chart_rounded,
                        color: ext.textPrimary,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Riesgo Estadístico MTPE (${diagnostico.riesgoEstadistico!.periodo})',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontSize: 14,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Notificaciones mortales registradas en ${diagnostico.riesgoEstadistico!.actividad}: ${diagnostico.riesgoEstadistico!.totalAccidentesMortales} casos.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Fuente: ${diagnostico.riesgoEstadistico!.fuente} (${diagnostico.riesgoEstadistico!.licencia})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // 7. Lista de Materiales y Presupuesto
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Materiales y Presupuesto',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  PrecioRango(
                    min: diagnostico.presupuesto.min,
                    max: diagnostico.presupuesto.max,
                    moneda: diagnostico.presupuesto.moneda,
                    large: true,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                diagnostico.presupuesto.nota,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    for (int i = 0; i < diagnostico.materiales.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    diagnostico.materiales[i].nombre,
                                    style: Theme.of(context).textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Cantidad: ${diagnostico.materiales[i].cantidad} ${diagnostico.materiales[i].unidad}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            PrecioRango(
                              min: diagnostico.materiales[i].precioMin,
                              max: diagnostico.materiales[i].precioMax,
                              moneda: diagnostico.presupuesto.moneda,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 8. Aviso legal obligatorio
              AvisoLegal(textoPersonalizado: diagnostico.avisoLegal),
            ],
          ),
        ),
      ),
    );
  }

  /// Regla de Seguridad #2 (No negociable · Sección 4.2 de plan.md):
  /// Con semáforo rojo, la app bloquea el Modo en Vivo para ese trabajo y
  /// el botón principal pasa a ser "Llamar a un maestro".
  Widget _buildSafetyActionSection(BuildContext context, bool esRojo) {
    final ext = context.argosTheme;

    if (esRojo) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 58,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MaestrosScreen(
                      categoriaInicial: diagnostico.problema.categoria,
                      maestrosIniciales: diagnostico.maestrosSugeridos,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.phone_in_talk_rounded, size: 22),
              label: const Text('Llamar a un maestro'),
            ),
          ),
          const SizedBox(height: 10),
          // Botón de Modo en Vivo explícitamente bloqueado por seguridad
          SizedBox(
            height: 52,
            child: OutlinedButton.icon(
              onPressed: null,
              icon: Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: ext.textSecondary,
              ),
              label: Text(
                'Modo en Vivo bloqueado por seguridad (Semáforo Rojo)',
                style: TextStyle(
                  fontSize: 13,
                  color: ext.textSecondary,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LiveScreen(
                tareaInicial: diagnostico.problema.titulo,
              ),
            ),
          );
        },
        icon: const Icon(Icons.videocam_rounded, size: 24),
        label: const Text('Iniciar Modo en Vivo con guía'),
      ),
    );
  }
}
