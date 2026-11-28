import 'package:flutter/material.dart';

/// Paleta de colores oficial de Argos (Sección 6 de plan.md).
/// Regla estricta: Rojo, verde y amarillo del semáforo son INMUTABLES
/// y NO se usan para nada más en la interfaz.
class ArgosColors {
  ArgosColors._();

  // ===========================================================================
  // TEMA OSCURO · TORMENTA (Por defecto: interiores, poca luz, Modo en Vivo)
  // ===========================================================================
  /// 60% dominante - Fondo (charcoal)
  static const Color tormentaBackground = Color(0xFF2D3033);

  /// 30% secundario - Tarjetas y contenedores (stormy sea)
  static const Color tormentaCard = Color(0xFF335252);

  /// Superficie secundaria
  static const Color tormentaSurfaceSecondary = Color(0xFF3A4448);

  /// Bordes
  static const Color tormentaBorder = Color(0xFF4A6264);

  /// Texto principal
  static const Color tormentaTextPrimary = Color(0xFFEEF2F3);

  /// Texto secundario
  static const Color tormentaTextSecondary = Color(0xFFB5C2C6);

  /// 10% acento - Botón principal CTA (fog)
  static const Color tormentaCtaBg = Color(0xFFD4DDE1);

  /// Texto sobre CTA en Tormenta
  static const Color tormentaCtaText = Color(0xFF1F2326);

  // ===========================================================================
  // TEMA CLARO · BOSQUE (Exterior con sol fuerte)
  // ===========================================================================
  /// 60% dominante - Fondo (marble)
  static const Color bosqueBackground = Color(0xFFF3EBDD);

  /// Tarjetas
  static const Color bosqueCard = Color(0xFFFFFDF8);

  /// Superficie secundaria
  static const Color bosqueSurfaceSecondary = Color(0xFFE9DFCD);

  /// Bordes
  static const Color bosqueBorder = Color(0xFFD9CDB8);

  /// Texto principal (bark)
  static const Color bosqueTextPrimary = Color(0xFF2A2922);

  /// Texto secundario
  static const Color bosqueTextSecondary = Color(0xFF5E5A4C);

  /// 30% secundario - Botón secundario (borde) y perfil activo (leaves)
  static const Color bosqueSecondary = Color(0xFF506D2F);

  /// Texto sobre secundario en Bosque
  static const Color bosqueSecondaryText = Color(0xFF3E5423);

  /// Códigos de norma y enlaces (brownstone)
  static const Color bosqueNormaLink = Color(0xFF7D5642);

  /// 10% acento - Botón principal CTA (bark)
  static const Color bosqueCtaBg = Color(0xFF2A2922);

  /// Texto sobre CTA en Bosque (marble)
  static const Color bosqueCtaText = Color(0xFFF3EBDD);

  // ===========================================================================
  // SEMÁFORO DE SEGURIDAD (INMUTABLE EN AMBOS TEMAS)
  // ===========================================================================
  /// Nivel Verde: "Verde · Hazlo tú con guía"
  static const Color semaforoVerde = Color(0xFF1E7F45);
  static const Color semaforoVerdeTexto = Color(0xFFFFFFFF);

  /// Nivel Amarillo: "Amarillo · Con cuidado y EPP"
  static const Color semaforoAmarillo = Color(0xFFF2B705);
  static const Color semaforoAmarilloTexto = Color(0xFF1F1A00);

  /// Nivel Rojo: "Rojo · Llama a un maestro" y Alerta "¡PARA!"
  static const Color semaforoRojo = Color(0xFFC0281E);
  static const Color semaforoRojoTexto = Color(0xFFFFFFFF);

  /// Carcasa del semáforo visual y luces apagadas
  static const Color semaforoCarcasa = Color(0xFF1E2124);
  static const Color semaforoLuzApagada = Color(0xFF3B3F45);
}
