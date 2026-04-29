import 'package:flutter/material.dart';

/// Palette de couleurs BiblioSmart
/// Même palette que l'interface web admin/bibliothécaire
class AppColors {
  AppColors._();

  // ── Couleurs principales ──
  static const primary      = Color(0xFF4361EE);
  static const primaryDark  = Color(0xFF2D47C8);
  static const primaryLight = Color(0xFFEEF1FF);
  static const secondary    = Color(0xFFF72585);
  static const green        = Color(0xFF06D6A0);
  static const greenLight   = Color(0xFFE6FAF5);
  static const orange       = Color(0xFFFB8500);
  static const orangeLight  = Color(0xFFFFF4E6);
  static const yellow       = Color(0xFFFFBE0B);
  static const purple       = Color(0xFF7B2FF7);
  static const red          = Color(0xFFEF4444);
  static const redLight     = Color(0xFFFFF0F0);

  // ── Surfaces ──
  static const bg           = Color(0xFFF5F6FA);
  static const white        = Color(0xFFFFFFFF);
  static const textPrimary  = Color(0xFF1A1D2E);
  static const textMuted    = Color(0xFF8890B0);
  static const border       = Color(0xFFE8EAF0);

  // ── Ombres ──
  static const shadowColor  = Color(0x1A4361EE);

  // ── Gradients ──
  static const List<Color> gradientPrimary = [primary, purple];
  static const List<Color> gradientGreen   = [green, Color(0xFF0099CC)];
  static const List<Color> gradientSunset  = [secondary, Color(0xFFB5179E)];

  // ── Status colors ──
  static Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'EN_COURS':  return green;
      case 'EN_RETARD': return red;
      case 'RENDU':     return textMuted;
      case 'RESERVE':   return orange;
      case 'CONFIRME':  return primary;
      default:          return textMuted;
    }
  }

  static Color statusBg(String status) {
    switch (status.toUpperCase()) {
      case 'EN_COURS':  return greenLight;
      case 'EN_RETARD': return redLight;
      case 'RENDU':     return const Color(0xFFF0F0F0);
      case 'RESERVE':   return orangeLight;
      case 'CONFIRME':  return primaryLight;
      default:          return const Color(0xFFF0F0F0);
    }
  }
}