// lib/core/constants/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand ────────────────────────────────────────────────────────────────
  static const Color primary        = Color(0xFF6C63FF);
  static const Color primaryLight   = Color(0xFF9D97FF);
  static const Color primaryDark    = Color(0xFF3D35CC);

  // ── Priority ─────────────────────────────────────────────────────────────
  static const Color priorityHigh   = Color(0xFFE53935);
  static const Color priorityNormal = Color(0xFFFB8C00);
  static const Color priorityLow    = Color(0xFF43A047);

  // ── Status ───────────────────────────────────────────────────────────────
  static const Color success        = Color(0xFF43A047);
  static const Color warning        = Color(0xFFFB8C00);
  static const Color error          = Color(0xFFE53935);
  static const Color info           = Color(0xFF1E88E5);

  // ── Neutral ──────────────────────────────────────────────────────────────
  static const Color grey50         = Color(0xFFFAFAFA);
  static const Color grey100        = Color(0xFFF5F5F5);
  static const Color grey200        = Color(0xFFEEEEEE);
  static const Color grey400        = Color(0xFFBDBDBD);
  static const Color grey600        = Color(0xFF757575);
  static const Color grey800        = Color(0xFF424242);
  static const Color grey900        = Color(0xFF212121);

  // ── Category palette ─────────────────────────────────────────────────────
  static const List<Color> categoryColors = [
    Color(0xFF6C63FF),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF1E88E5),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
    Color(0xFFF4511E),
    Color(0xFFFFB300),
    Color(0xFF546E7A),
  ];

  static const List<String> categoryColorHexes = [
    '#6C63FF', '#E53935', '#43A047', '#FB8C00', '#1E88E5',
    '#8E24AA', '#00ACC1', '#F4511E', '#FFB300', '#546E7A',
  ];
}