library;

import 'package:flutter/painting.dart' show Color;

abstract final class AppColors {
  // ── Neutros ─────────────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  // ── Grays (claro → escuro) ──────────────────────────────────────────
  static const Color grayLightest = Color(0xFFF8F8F8);
  static const Color grayVeryLight = Color(0xFFF5F5F5);
  static const Color grayLight = Color(0xFFEAEAEA);
  static const Color grayDisabled = Color(0xFFCCCCCC);
  static const Color grayDisabledLight = Color(0xFFA0A0A0);
  static const Color grayMid = Color(0xFF8E8E8E);
  static const Color grayOutline = Color(0xFF7A7A7A);
  static const Color grayDarkDisabled = Color(0xFF707070);
  static const Color grayDark = Color(0xFF1A1A1A);
  static const Color grayDarker = Color(0xFF181818);
  static const Color grayDarkest = Color(0xFF101010);
  static const Color grayBlackish = Color(0xFF0D0D0D);

  // ── Tints (paleta light backgrounds) ────────────────────────────────
  static const Color paperBeige = Color(0xFFFAF7F2);
  static const Color skyTint = Color(0xFFEFF6FF);
  static const Color leafTint = Color(0xFFF1F8E9);
  static const Color roseTint = Color(0xFFFCE4EC);
  static const Color sandTint = Color(0xFFFFF8E1);
  static const Color lavenderTint = Color(0xFFF3E5F5);

  // ── Deep tints (paleta dark backgrounds) ────────────────────────────
  static const Color skyDeep = Color(0xFF12181F);
  static const Color leafDeep = Color(0xFF1A1F12);
  static const Color magentaDeep = Color(0xFF1F1218);
  static const Color sandDeep = Color(0xFF1F1A12);

  // ── Blues ───────────────────────────────────────────────────────────
  static const Color blueBrand = Color(0xFF0B5FFF);
  static const Color blueMaterial = Color(0xFF1976D2);
  static const Color blueLight = Color(0xFF80B4FF);
  static const Color blueDeep = Color(0xFF001E36);

  // ── Indigos ─────────────────────────────────────────────────────────
  static const Color indigo = Color(0xFF6366F1);
  static const Color indigoLight = Color(0xFFA0A8FF);
  static const Color indigoDeep = Color(0xFF1F1F4D);

  // ── Reds ────────────────────────────────────────────────────────────
  static const Color redError = Color(0xFFB3261E);
  static const Color redPicker = Color(0xFFB00020);
  static const Color redCoral = Color(0xFFFFB4AB);
  static const Color redDeep = Color(0xFF690005);
  static const Color redHighContrast = Color(0xFFFF6B6B);

  // ── Greens ──────────────────────────────────────────────────────────
  static const Color greenForest = Color(0xFF1B5E20);
  static const Color greenMaterial = Color(0xFF388E3C);
  static const Color greenLight = Color(0xFF7DD58B);
  static const Color greenDeep = Color(0xFF003915);
  static const Color greenHighContrast = Color(0xFF6BFF6B);

  // ── Oranges / Browns / Yellows ──────────────────────────────────────
  static const Color brownWarning = Color(0xFF7A4F00);
  static const Color orangeMaterial = Color(0xFFF57C00);
  static const Color orangeLight = Color(0xFFFFD08A);
  static const Color orangeDeep = Color(0xFF3A2200);
  static const Color orangeHighContrast = Color(0xFFFFB36B);
  static const Color orangeDebug = Color(0xFFFF6F00);
  static const Color orangeDebugTransparent = Color(0x33FF6F00);
  static const Color yellowPure = Color(0xFFFFFF00);

  // ── Purples / Blue-grays / Cyans ────────────────────────────────────
  static const Color purpleMaterial = Color(0xFF7B1FA2);
  static const Color blueGray = Color(0xFF455A64);
  static const Color cyanPure = Color(0xFF00FFFF);

  // ── Beiges (example app curated palette) ────────────────────────────
  static const Color beigeLight = Color(0xFFFAF5E5);
  static const Color beigeMid = Color(0xFFE8DCC4);

  // ── Violets (example app curated dark palette) ──────────────────────
  static const Color violetDeep = Color(0xFF1B1B2F);
  static const Color violetMid = Color(0xFF2A2A3F);
}
