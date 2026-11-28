import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/models/diagnostico_model.dart';
import '../../core/config/app_state_provider.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';

/// Pantalla de Maestros Cercanos (P1 · Sección 4.4, 7.6 y 8 Dev 4):
/// Regla de seguridad #4 (No negociable):
/// Maestros, reseñas y precios de demo son ficticios y se rotulan explícitamente
/// con el banner "Datos de demostración" y "Dato de ejemplo".
class MaestrosScreen extends StatefulWidget {
  final String categoriaInicial;
  final List<MaestroSugerido>? maestrosIniciales;

  const MaestrosScreen({
    super.key,
    this.categoriaInicial = 'electricidad',
    this.maestrosIniciales,
  });

  @override
  State<MaestrosScreen> createState() => _MaestrosScreenState();
}

class _MaestrosScreenState extends State<MaestrosScreen> {
  List<MaestroSugerido> _maestros = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    if (widget.maestrosIniciales != null &&
        widget.maestrosIniciales!.isNotEmpty) {
      _maestros = widget.maestrosIniciales!;
      _cargando = false;
    } else {
      _cargarMaestros();
    }
  }

  Future<void> _cargarMaestros() async {
    final appState = context.read<AppStateProvider>();
    try {
      final res = await appState.apiClient.obtenerMaestros(
        categoria: widget.categoriaInicial,
      );
      if (mounted) {
        setState(() {
          _maestros = res.maestros;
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
        title: const Text('Maestros cercanos'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner obligatorio "Datos de demostración" (Sección 4.4 y 8 P1)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ext.surfaceSecondary,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: ext.border, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      color: ext.textPrimary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Datos de demostración',
                            style: TextStyle(
                              fontFamily: ArgosTheme.fontHeading,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: ext.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Los perfiles y teléfonos mostrados aquí son ficticios para fines de la demo.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text(
                'Especialistas para trabajos de alto riesgo',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Cuando el semáforo sale Rojo, Argos bloquea la guía de bricolaje y recomienda acudir a un técnico calificado.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ext.textSecondary,
                    ),
              ),
              const SizedBox(height: 18),

              if (_cargando)
                const Center(child: CircularProgressIndicator())
              else
                ..._maestros.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: ext.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: ext.border),
                                  ),
                                  child: Text(
                                    'Dato de ejemplo',
                                    style: TextStyle(
                                      fontFamily: ArgosTheme.fontMono,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                      color: ext.textSecondary,
                                    ),
                                  ),
                                ),
                                Text(
                                  'A ${m.distanciaKm.toStringAsFixed(1)} km',
                                  style: TextStyle(
                                    fontFamily: ArgosTheme.fontMono,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: ext.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              m.nombre,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m.oficio,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: ext.textSecondary),
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Dato de ejemplo: contacto simulado con ${m.nombre} (${m.telefono})',
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.call_rounded, size: 20),
                                label: Text('Contactar (${m.telefono})'),
                              ),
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
