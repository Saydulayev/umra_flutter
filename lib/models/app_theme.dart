import 'package:flutter/material.dart';

enum AppTheme {
  nur, // Light theme (Nur = Light in Arabic)
  layl; // Dark theme (Layl = Night in Arabic)

  String get name {
    switch (this) {
      case AppTheme.nur:
        return 'nur';
      case AppTheme.layl:
        return 'layl';
    }
  }

  bool get isDark => this == AppTheme.layl;

  // Primary accent — emerald green
  // #098055 chosen for Nur: contrast 4.63:1 on #F7F7F7 (WCAG AA for text + UI components)
  Color get primaryColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFF098055);
      case AppTheme.layl:
        return const Color(0xFF34D399);
    }
  }

  // Secondary accent — gold
  Color get secondaryColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFFCFAF5A);
      case AppTheme.layl:
        return const Color(0xFFE6C878);
    }
  }

  // Page / scaffold background
  Color get backgroundColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFFF7F7F7);
      case AppTheme.layl:
        return const Color(0xFF101010);
    }
  }

  // Card / surface background
  Color get lightBackgroundColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFFFFFFFF);
      case AppTheme.layl:
        return const Color(0xFF1A1A1A);
    }
  }

  // Primary text
  Color get textColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFF1C1C1E);
      case AppTheme.layl:
        return const Color(0xFFEAEAEC);
    }
  }

  // Secondary / muted text
  Color get secondaryTextColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFF6B7280);
      case AppTheme.layl:
        return const Color(0xFF9CA3AF);
    }
  }

  // Gradient top color (used in theme previews)
  Color get gradientTopColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFFF7F7F7);
      case AppTheme.layl:
        return const Color(0xFF101010);
    }
  }

  // Circle preview color in theme selector
  Color get previewColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFF098055);
      case AppTheme.layl:
        return const Color(0xFF34D399);
    }
  }

  // ── Контрастные пары для акцентных заливок (WCAG AA) ──────────────────────
  //
  // В тёмных темах primary — яркий mint (#34D399/#32C698): белый текст на нём
  // даёт ~2:1 и не читается (особенно на солнце). Как и системный green в
  // тёмной теме iOS, текст на такой заливке должен быть тёмным.

  /// Цвет текста/иконок ПОВЕРХ primary-заливки (кнопки, закрашенные кружки).
  Color get onPrimaryColor {
    switch (this) {
      case AppTheme.nur:
        return Colors.white; // на #098055 ≈ 5.0:1
      case AppTheme.layl:
        return const Color(0xFF07231A); // на #34D399 ≈ 9:1
    }
  }

  /// Цвет текста/иконок ПОВЕРХ золотой (secondary) заливки.
  /// Золото светлое во всех темах — белый на нём ≈ 1.7–2.1:1, нужен тёмный.
  Color get onSecondaryColor => const Color(0xFF3A2C0C);

  /// Акцентный текст primary-цветом на светлой/тонированной подложке.
  /// В nur сам primary (#098055) на тонированной капсуле ≈ 4.2:1 — чуть ниже
  /// AA, поэтому для текста берём затемнённый вариант.
  Color get primaryAccentTextColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFF067349); // ≈ 5:1 на тонированной капсуле
      case AppTheme.layl:
        return primaryColor; // на тёмной подложке mint читается (≈ 6:1)
    }
  }

  /// Акцентный текст золотом. В nur яркое золото (#CFAF5A) на светлом фоне
  /// ≈ 2:1 — для текста используется тёмное золото; заливкам и иконкам
  /// остаётся яркое (secondaryColor).
  Color get goldAccentTextColor {
    switch (this) {
      case AppTheme.nur:
        return const Color(0xFF8C6D1F); // ≈ 4.5:1 на светлом
      case AppTheme.layl:
        return secondaryColor; // на тёмной подложке ≈ 6:1
    }
  }

  // Text section background (same as page background)
  Color get textBackgroundColor => backgroundColor;

  // Active button color
  Color get activeButtonColor => primaryColor;

  // Border color (theme-appropriate opacity)
  Color get borderColor {
    switch (this) {
      case AppTheme.nur:
        return Colors.black.withValues(alpha: 0.14);
      case AppTheme.layl:
        return Colors.white.withValues(alpha: 0.12);
    }
  }

  // Card shadow color
  Color get cardShadowColor {
    switch (this) {
      case AppTheme.nur:
        return Colors.black.withValues(alpha: 0.10);
      case AppTheme.layl:
        return Colors.black.withValues(alpha: 0.45);
    }
  }

  Color get errorColor {
    if (isDark) return const Color(0xFFEF4444);
    return const Color(0xFFDC2626);
  }

  Color get successColor {
    if (isDark) return const Color(0xFF34D399);
    return const Color(0xFF10B981);
  }

  Color get disabledButtonBackgroundColor {
    if (isDark) return const Color(0xFF374151);
    return const Color(0xFFE5E7EB);
  }

  Color get disabledButtonForegroundColor {
    if (isDark) return const Color(0xFF6B7280);
    return const Color(0xFF9CA3AF);
  }
}
