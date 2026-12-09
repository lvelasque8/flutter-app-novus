import 'package:flutter/material.dart';

/// Paleta oscura de Novus con acento cyan.
class AppColors {
  AppColors._();

  // Marca
  static const Color primary = Color(0xFF22D3EE);
  static const Color primaryDark = Color(0xFF0891B2);
  static const Color primaryLight = Color(0xFF67E8F9);
  static const Color primaryContainer = Color(0xFF164E63);
  static const Color onPrimary = Color(0xFF06181C);
  static const Color onPrimaryContainer = Color(0xFFA5F3FC);

  static const Color secondary = Color(0xFF34D399);
  static const Color secondaryDark = Color(0xFF10B981);
  static const Color secondaryLight = Color(0xFF6EE7B7);
  static const Color secondaryContainer = Color(0xFF0F2E22);
  static const Color onSecondary = Color(0xFF052E22);
  static const Color onSecondaryContainer = Color(0xFF6EE7B7);

  static const Color tertiary = Color(0xFF93C5FD);
  static const Color tertiaryDark = Color(0xFF60A5FA);
  static const Color tertiaryLight = Color(0xFFBFDBFE);
  static const Color tertiaryContainer = Color(0xFF1E3A8A);
  static const Color onTertiary = Color(0xFF0B1B33);
  static const Color onTertiaryContainer = Color(0xFFBFDBFE);

  static const Color error = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFCA5A5);
  static const Color errorContainer = Color(0xFF3B1515);
  static const Color onError = Color(0xFF1F0A0A);
  static const Color onErrorContainer = Color(0xFFFCA5A5);

  // Superficies
  static const Color surface = Color(0xFF17171C);
  static const Color surfaceDark = Color(0xFF0D0D11);
  static const Color surfaceContainer = Color(0xFF0F0F13);
  static const Color surfaceContainerHigh = Color(0xFF15151A);
  static const Color onSurface = Color(0xFFFFFFFF);
  static const Color onSurfaceVariant = Color(0xFFA1A1AA);
  static const Color onSurfaceVariantLight = Color(0xFF71717A);

  static const Color background = Color(0xFF0A0A0D);
  static const Color backgroundDark = Color(0xFF0A0A0D);
  static const Color onBackground = Color(0xFFFFFFFF);
  static const Color onBackgroundVariant = Color(0xFFA1A1AA);

  static const Color outline = Color(0xFF27272A);
  static const Color outlineVariant = Color(0xFF232329);
  static const Color outlineLight = Color(0xFF2B2B32);

  static const Color accent = Color(0xFF67E8F9);
  static const Color accentDark = Color(0xFF22D3EE);
  static const Color accentLight = Color(0xFFA5F3FC);
  static const Color accentContainer = Color(0xFF164E63);
  static const Color onAccent = Color(0xFF06181C);
  static const Color onAccentContainer = Color(0xFFA5F3FC);

  static const Color success = Color(0xFF34D399);
  static const Color successContainer = Color(0xFF0F2E22);
  static const Color onSuccess = Color(0xFF052E22);
  static const Color onSuccessContainer = Color(0xFF6EE7B7);

  static const Color warning = Color(0xFFFBBF24);
  static const Color warningContainer = Color(0xFF3B2A0A);
  static const Color onWarning = Color(0xFF2B1D05);
  static const Color onWarningContainer = Color(0xFFFCD34D);

  static const Color info = Color(0xFF60A5FA);
  static const Color infoContainer = Color(0xFF172554);
  static const Color onInfo = Color(0xFF0A0A0D);
  static const Color onInfoContainer = Color(0xFFBFDBFE);

  static const Color shadow = Color(0x66000000);
  static const Color shadowLight = Color(0x33000000);
  static const Color shadowDark = Color(0x99000000);

  static const Color overlay = Color(0x99000000);
  static const Color overlayLight = Color(0x66000000);
  static const Color overlayDark = Color(0xCC000000);

  static const Color transparent = Color(0x00000000);

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textHint = Color(0xFF71717A);
  static const Color textFaint = Color(0xFF52525B);

  static const Color gray50 = Color(0xFFFAFAFA);
  static const Color gray100 = Color(0xFFF4F4F5);
  static const Color gray200 = Color(0xFF2B2B32);
  static const Color gray300 = Color(0xFF3F3F46);
  static const Color gray400 = Color(0xFF71717A);
  static const Color gray500 = Color(0xFF71717A);
  static const Color gray600 = Color(0xFF52525B);
  static const Color gray700 = Color(0xFF3F3F46);
  static const Color gray800 = Color(0xFF27272A);
  static const Color gray900 = Color(0xFF18181B);

  // Gradientes de marca
  static const LinearGradient canvasGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0, 0.5, 1],
    colors: [
      Color(0xFF0F2B33),
      Color(0xFF0A0A0D),
      Color(0xFF0A0A0D),
    ],
  );

  static const LinearGradient chartGradient = LinearGradient(
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
    colors: [Color(0xFF0891B2), Color(0xFF67E8F9)],
  );

  static const LinearGradient cardGlow = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x2922D3EE), Color(0x0022D3EE)],
  );

  static ColorScheme get colorScheme => const ColorScheme.dark(
        primary: primary,
        onPrimary: onPrimary,
        primaryContainer: primaryContainer,
        onPrimaryContainer: onPrimaryContainer,
        secondary: secondary,
        onSecondary: onSecondary,
        secondaryContainer: secondaryContainer,
        onSecondaryContainer: onSecondaryContainer,
        tertiary: tertiary,
        onTertiary: onTertiary,
        tertiaryContainer: tertiaryContainer,
        onTertiaryContainer: onTertiaryContainer,
        error: error,
        onError: onError,
        errorContainer: errorContainer,
        onErrorContainer: onErrorContainer,
        surface: surface,
        onSurface: onSurface,
        surfaceContainer: surfaceContainer,
        surfaceContainerHigh: surfaceContainerHigh,
        onSurfaceVariant: onSurfaceVariant,
        outline: outline,
        outlineVariant: outlineVariant,
        shadow: shadowDark,
        scrim: overlayDark,
      );

  static ColorScheme get lightColorScheme => colorScheme;
  static ColorScheme get darkColorScheme => colorScheme;
}
