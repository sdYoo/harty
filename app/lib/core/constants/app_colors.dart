import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Brand ──
  static const primary = Color(0xFF6C63FF);       // 하티 바이올렛
  static const primaryLight = Color(0xFFEEECFF);   // 바이올렛 틴트
  static const primaryMuted = Color(0xFF9B95FF);   // 바이올렛 뮤트

  // ── Semantic ──
  static const success = Color(0xFF34C77B);
  static const warning = Color(0xFFFFB547);
  static const error = Color(0xFFFF6B6B);

  // ── Neutral ──
  static const background = Color(0xFFF7F7FB);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1E1E2E);
  static const textSecondary = Color(0xFF8E8E9A);
  static const textHint = Color(0xFFBBBBC5);
  static const border = Color(0xFFEBEBF0);
  static const divider = Color(0xFFF2F2F6);

  // ── Legacy aliases (다른 파일 호환) ──
  static const hartyBlue = primary;
  static const healingGreen = success;
  static const warmCoral = error;
  static const helpful = primary;
  static const support = Color(0xFFFF8A9B);
  static const sympathy = success;
}
