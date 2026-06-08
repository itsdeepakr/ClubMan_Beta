import 'package:flutter/material.dart';

/// Clubman Application – Brand Color Palette
/// Every hex value here is authoritative; do NOT override elsewhere.
abstract final class AppColors {
  // ── Brand ──────────────────────────────────────────────────────────────────
  /// Primary brand red – buttons, FABs, active nav, CTAs, key KPI cards
  static const Color primaryRed = Color(0xFFE00026);

  // ── Surfaces ───────────────────────────────────────────────────────────────
  /// Warm ivory – app/dashboard backgrounds, page surfaces
  static const Color backgroundIvory = Color(0xFFF5F0EA);

  /// White – cards, containers, bottom sheets, dialogs
  static const Color cardSurface = Color(0xFFFFFFFF);

  // ── Typography ─────────────────────────────────────────────────────────────
  /// Dark brown-black – main headings & body text
  static const Color textPrimary = Color(0xFF231815);

  /// Muted brown-grey – subtitles, disabled text, secondary labels
  static const Color textSecondary = Color(0xFF6E625D);

  // ── Borders ────────────────────────────────────────────────────────────────
  /// Warm light border – dividers, outlines, input borders
  static const Color border = Color(0xFFDDD3CB);

  // ── Highlight / Alert ──────────────────────────────────────────────────────
  /// Soft peach – highlighted rows, mild alert backgrounds
  static const Color highlightBackground = Color(0xFFF7E9D8);

  // ── Semantic ───────────────────────────────────────────────────────────────
  /// Green – success states, Paid badges
  static const Color success = Color(0xFF2E7D32);

  /// Amber – warnings, Pending badges
  static const Color warning = Color(0xFFF9A825);

  /// Deep red – errors, Overdue balances, critical alerts
  static const Color error = Color(0xFFC62828);

  // ── Derived convenience tones ──────────────────────────────────────────────
  static const Color primaryRedLight = Color(0xFFFFE0E5);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color warningLight = Color(0xFFFFF8E1);
  static const Color errorLight = Color(0xFFFFEBEE);

  /// Transparent overlay used for scrim / modal barriers
  static const Color scrim = Color(0x80000000);
}
