import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/api/models/diagnostico_model.dart';
import '../../core/config/app_state_provider.dart';
import '../../core/theme/argos_theme.dart';
import '../../core/widgets/aviso_legal.dart';
import '../../core/widgets/norma_chip.dart';
import '../../core/widgets/precio_rango.dart';
import '../../core/widgets/semaforo_badge.dart';
import '../diagnostico/nuevo_diagnostico_screen.dart';
import '../diagnostico/resultado_diagnostico_screen.dart';
import '../diagnostico/widgets/norma_pasaje_sheet.dart';
import '../live/live_screen.dart';
import '../maestros/maestros_screen.dart';
import '../pasaporte/pasaporte_screen.dart';

/// Pantalla Home (P0 · Sección 6 y Sección 8 Dev 4):
/// - Saludo + botón sol/luna (Tormenta / Bosque)
/// - Selector Hogar / Maestro
/// - CTA "Iniciar Modo en Vivo"
/// - Botón "Nuevo diagnóstico"
/// - Tarjeta de diagnóstico reciente
/// - Acceso a Pasaporte del Maestro (P1) y AvisoLegal obligatorio
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final themeProvider = context.watch<ThemeProvider>();
    final appState = context.watch<AppStateProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final diagReciente = appState.ultimoDiagnostico;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: ext.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: ext.border),
              ),
              child: Icon(
                Icons.remove_red_eye_rounded,
                color: ext.ctaBackground,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ARGOS'),
                Text(
                  isDark ? 'Tema Tormenta' : 'Tema Bosque',
                  style: TextStyle(
                    fontFamily: ArgosTheme.fontBody,
                    fontSize: 11,
                    color: ext.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Toggle Mock / Backend real para facilitar pruebas durante H1/H2
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ActionChip(
              tooltip: 'Alternar entre modo Mock local y Backend real',
              avatar: Icon(
                appState.useMock ? Icons.science_rounded : Icons.cloud_done_rounded,
                size: 16,
                color: ext.textPrimary,
              ),
              label: Text(
                appState.useMock ? 'MOCK' : 'LIVE API',
                style: TextStyle(
                  fontFamily: ArgosTheme.fontMono,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                  color: ext.textPrimary,
                ),
              ),
              backgroundColor: ext.surfaceSecondary,
              side: BorderSide(color: ext.border),
              onPressed: () => appState.setUseMock(!appState.useMock),
            ),
          ),
          // Botón sol/luna (Sección 6: controles de mínimo 48 dp)
          IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            tooltip: isDark ? 'Cambiar a Claro · Bosque' : 'Cambiar a Oscuro · Tormenta',
            icon: Icon(
              isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              color: ext.textPrimary,
            ),
            onPressed: () => themeProvider.toggleTheme(
              Theme.of(context).brightness,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Saludo
              Text(
                appState.esMaestro
                    ? 'Hola, Maestro Carlos'
                    : 'Hola, bienvenido a casa',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 4),
              Text(
                appState.esMaestro
                    ? 'Trabaja seguro con respaldo del RNE y construye tu portafolio MTPE.'
                    : 'Veamos qué necesitas reparar hoy sin accidentes ni errores ocultos.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ext.textSecondary,
                    ),
              ),
              const SizedBox(height: 18),

              // Selector Hogar / Maestro (mínimo 48 dp)
              _buildProfileSelector(context, appState),
              const SizedBox(height: 20),

              // Tarjeta Hero: Iniciar Modo en Vivo + Nuevo Diagnóstico
              _buildPrimaryActionsCard(context, appState),
              const SizedBox(height: 22),

              // Diagnóstico reciente
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Diagnóstico reciente',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: ext.textPrimary,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ResultadoDiagnosticoScreen(
                            diagnostico: diagReciente,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Ver detalle'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildRecentDiagnosisCard(context, diagReciente),
              const SizedBox(height: 18),

              // Accesos P1 (Pasaporte del Maestro y Maestros cercanos)
              _buildP1Shortcuts(context, appState),
              const SizedBox(height: 20),

              // Aviso legal obligatorio en todas las pantallas principales
              const AvisoLegal(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSelector(
    BuildContext context,
    AppStateProvider appState,
  ) {
    final ext = context.argosTheme;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: ext.surfaceSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ext.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ProfileTabButton(
              selected: appState.esMaestro,
              icon: Icons.engineering_rounded,
              label: 'Modo Maestro',
              subtitle: 'Oficio + RNE + MTPE',
              onTap: () => appState.setPerfil('maestro'),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _ProfileTabButton(
              selected: !appState.esMaestro,
              icon: Icons.home_repair_service_rounded,
              label: 'Modo Hogar',
              subtitle: 'Guía paso a paso',
              onTap: () => appState.setPerfil('hogar'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionsCard(
    BuildContext context,
    AppStateProvider appState,
  ) {
    final ext = context.argosTheme;
    return Card(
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
                    Icons.videocam_rounded,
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
                        'Copiloto en Tiempo Real',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Cámara + voz con Gemini Live y vigía de seguridad activo.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // CTA Principal: Iniciar Modo en Vivo (>= 56 dp)
            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const LiveScreen(
                        tareaInicial: 'Cambiar tomacorriente con puesta a tierra',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.play_circle_fill_rounded, size: 24),
                label: const Text('Iniciar Modo en Vivo'),
              ),
            ),
            const SizedBox(height: 12),
            // Botón secundario: Nuevo diagnóstico (>= 52 dp)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const NuevoDiagnosticoScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_a_photo_rounded, size: 20),
                label: const Text('Nuevo diagnóstico y presupuesto'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentDiagnosisCard(
    BuildContext context,
    DiagnosticoResponse diag,
  ) {
    final ext = context.argosTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ResultadoDiagnosticoScreen(diagnostico: diag),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SemaforoBadge(
                nivel: diag.nivelEfectivo,
                compact: true,
              ),
              const SizedBox(height: 12),
              Text(
                diag.problema.titulo,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                diag.problema.descripcion,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ext.textSecondary,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (diag.normas.isNotEmpty)
                    NormaChip(
                      codigo: diag.normas.first.codigo,
                      normaCompleta: diag.normas.first,
                      onTap: () => NormaPasajeSheet.show(
                        context,
                        diag.normas.first,
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: ext.surfaceSecondary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ext.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.payments_outlined,
                          size: 16,
                          color: ext.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        PrecioRango(
                          min: diag.presupuesto.min,
                          max: diag.presupuesto.max,
                          moneda: diag.presupuesto.moneda,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildP1Shortcuts(BuildContext context, AppStateProvider appState) {
    final ext = context.argosTheme;
    return Row(
      children: [
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PasaporteScreen(),
                ),
              );
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ext.surfaceSecondary,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    color: ext.textPrimary,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pasaporte MTPE',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 14,
                              ),
                        ),
                        Text(
                          'Portafolio de obra',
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
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MaestrosScreen(),
                ),
              );
            },
            child: Container(
              constraints: const BoxConstraints(minHeight: 68),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ext.surfaceSecondary,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ext.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.engineering_outlined,
                    color: ext.textPrimary,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Maestros cercanos',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: 14,
                              ),
                        ),
                        Text(
                          'Directorio de apoyo',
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
      ],
    );
  }
}

class _ProfileTabButton extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileTabButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ext = context.argosTheme;
    final bgColor = selected ? ext.secondaryAccent : Colors.transparent;
    final fgColor = selected ? ext.secondaryAccentText : ext.textSecondary;

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: fgColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontFamily: ArgosTheme.fontHeading,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: fgColor,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: ArgosTheme.fontBody,
                        fontSize: 11,
                        color: fgColor.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
