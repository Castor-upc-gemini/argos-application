import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/models/sesion_model.dart';
import '../../core/config/app_state_provider.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import '../../core/widgets/norma_chip.dart';

/// Pantalla Pasaporte del Maestro (P1 · Sección 3 P1, 7.6 y 8 Dev 4):
/// - Presentado explícitamente como "Portafolio de preparación para certificación MTPE"
///   (no como evidencia oficial, ya que la certificación la otorgan centros autorizados por el MTPE).
/// - Lista cada trabajo guiado con sus normas RNE seguidas y alertas atendidas.
class PasaporteScreen extends StatefulWidget {
  final String maestroId;

  const PasaporteScreen({
    super.key,
    this.maestroId = 'mae_demo',
  });

  @override
  State<PasaporteScreen> createState() => _PasaporteScreenState();
}

class _PasaporteScreenState extends State<PasaporteScreen> {
  PasaporteResponse? _pasaporte;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarPasaporte();
  }

  Future<void> _cargarPasaporte() async {
    final appState = context.read<AppStateProvider>();
    try {
      final res = await appState.apiClient.obtenerPasaporte(widget.maestroId);
      if (mounted) {
        setState(() {
          _pasaporte = res;
          _cargando = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pasaporte del Maestro'),
      ),
      body: SafeArea(
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : _pasaporte == null
                ? const Center(child: Text('No se pudo cargar el portafolio.'))
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Tarjeta de identidad del maestro + Etiqueta MTPE
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ext.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: ext.border),
                                  ),
                                  child: Text(
                                    _pasaporte!.etiqueta,
                                    style: TextStyle(
                                      fontFamily: ArgosTheme.fontMono,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                      color: ext.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                     CircleAvatar(
                                      radius: 28,
                                      backgroundColor: ext.surfaceSecondary,
                                      child: Icon(
                                        Icons.engineering_rounded,
                                        size: 30,
                                        color: ext.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _pasaporte!.maestroNombre,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineMedium,
                                          ),
                                          Text(
                                            _pasaporte!.maestroOficio,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: ext.textSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: ext.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: ext.border),
                                  ),
                                  child: Text(
                                    'Nota: Este historial es un portafolio de preparación técnica basado en el RNE. La certificación oficial de competencias laborales es otorgada únicamente por centros autorizados por el MTPE.',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),

                        Text(
                          'Trabajos guiados según norma (${_pasaporte!.trabajos.length})',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 10),

                        ..._pasaporte!.trabajos.map(
                          (trabajo) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          trabajo.fecha.split('T').first,
                                          style: TextStyle(
                                            fontFamily: ArgosTheme.fontMono,
                                            fontSize: 12,
                                            color: ext.textSecondary,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: ext.surfaceSecondary,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Alertas atendidas: ${trabajo.alertasAtendidas}',
                                            style: TextStyle(
                                              fontFamily: ArgosTheme.fontMono,
                                              fontSize: 11,
                                              color: ext.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      trabajo.titulo,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: trabajo.normas
                                          .map((n) => NormaChip(codigo: n))
                                          .toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const AvisoLegal(),
                      ],
                    ),
                  ),
      ),
    );
  }
}
