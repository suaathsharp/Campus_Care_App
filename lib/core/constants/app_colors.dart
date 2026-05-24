import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand ──────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1E3A8A);
  static const Color accent = Color(0xFF0EA5E9);

  // ── Background ─────────────────────────────────────────────────
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Colors.white;

  // ── Text ───────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textHint = Color(0xFF94A3B8);

  // ── Divider ────────────────────────────────────────────────────
  static const Color divider = Color(0xFFE2E8F0);

  // ── Status colors ──────────────────────────────────────────────
  static const Color statusPending = Color(0xFFF59E0B);     // Amber
  static const Color statusInProgress = Color(0xFF0EA5E9);  // Blue
  static const Color statusCompleted = Color(0xFF10B981);   // Green

  // ── Category colors ─────────────────────────────────────────────
  static const Color hostelColor = Color(0xFF3B82F6);    // Blue
  static const Color canteenColor = Color(0xFFF59E0B);   // Amber/Orange
  static const Color behaviorColor = Color(0xFFEF4444);  // Red

  // ── Utility ────────────────────────────────────────────────────
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
}