import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => darkTheme;

  static ThemeData get darkTheme {
    final scheme = AppColors.colorScheme;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.transparent,
      canvasColor: AppColors.background,
      cardColor: AppColors.surface,
      dividerColor: AppColors.outlineVariant,
      hintColor: AppColors.textHint,
      disabledColor: AppColors.textFaint,
      indicatorColor: AppColors.primary,
      splashColor: const Color(0x2222D3EE),
      highlightColor: const Color(0x1122D3EE),
      dialogBackgroundColor: AppColors.surfaceDark,
      textTheme: _buildTextTheme(),
      appBarTheme: _buildAppBarTheme(),
      elevatedButtonTheme: _buildElevatedButtonTheme(),
      filledButtonTheme: _buildFilledButtonTheme(),
      outlinedButtonTheme: _buildOutlinedButtonTheme(),
      textButtonTheme: _buildTextButtonTheme(),
      inputDecorationTheme: _buildInputDecorationTheme(),
      cardTheme: _buildCardThemeData(),
      dialogTheme: _buildDialogThemeData(),
      bottomSheetTheme: _buildBottomSheetTheme(),
      chipTheme: _buildChipTheme(),
      bottomNavigationBarTheme: _buildBottomNavigationBarTheme(),
      navigationBarTheme: _buildNavigationBarTheme(),
      navigationRailTheme: _buildNavigationRailTheme(),
      switchTheme: _buildSwitchTheme(),
      progressIndicatorTheme: _buildProgressIndicatorTheme(),
      floatingActionButtonTheme: _buildFloatingActionButtonTheme(),
      snackBarTheme: _buildSnackBarTheme(),
      dividerTheme: _buildDividerTheme(),
      iconTheme: _buildIconTheme(),
      primaryIconTheme: _buildPrimaryIconTheme(),
      listTileTheme: _buildListTileTheme(),
      popupMenuTheme: _buildPopupMenuTheme(),
      tooltipTheme: _buildTooltipTheme(),
      datePickerTheme: _buildDatePickerTheme(),
      textSelectionTheme: _buildTextSelectionTheme(),
      scrollbarTheme: _buildScrollbarTheme(),
    );
  }

  static TextTheme _buildTextTheme() {
    return const TextTheme()
        .copyWith(
          displayLarge: AppTextStyles.displayLarge,
          displayMedium: AppTextStyles.displayMedium,
          displaySmall: AppTextStyles.displaySmall,
          headlineLarge: AppTextStyles.headlineLarge,
          headlineMedium: AppTextStyles.headlineMedium,
          headlineSmall: AppTextStyles.headlineSmall,
          titleLarge: AppTextStyles.titleLarge,
          titleMedium: AppTextStyles.titleMedium,
          titleSmall: AppTextStyles.titleSmall,
          bodyLarge: AppTextStyles.bodyLarge,
          bodyMedium: AppTextStyles.bodyMedium,
          bodySmall: AppTextStyles.bodySmall,
          labelLarge: AppTextStyles.labelLarge,
          labelMedium: AppTextStyles.labelMedium,
          labelSmall: AppTextStyles.labelSmall,
        )
        .apply(
          bodyColor: AppColors.onSurface,
          displayColor: AppColors.onSurface,
        );
  }

  static AppBarTheme _buildAppBarTheme() {
    return AppBarTheme(
      elevation: 0,
      centerTitle: true,
      titleTextStyle: AppTextStyles.titleLarge.copyWith(
        color: AppColors.onSurface,
      ),
      backgroundColor: AppColors.surfaceContainerHigh,
      foregroundColor: AppColors.onSurface,
      surfaceTintColor: AppColors.transparent,
      shadowColor: AppColors.transparent,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: AppColors.onSurface),
    );
  }

  static ElevatedButtonThemeData _buildElevatedButtonTheme() {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        disabledBackgroundColor: AppColors.gray300,
        disabledForegroundColor: AppColors.textHint,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium,
      ),
    );
  }

  static FilledButtonThemeData _buildFilledButtonTheme() {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium,
      ),
    );
  }

  static OutlinedButtonThemeData _buildOutlinedButtonTheme() {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryLight,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        side: const BorderSide(color: AppColors.outline),
        textStyle: AppTextStyles.buttonMedium,
      ),
    );
  }

  static TextButtonThemeData _buildTextButtonTheme() {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryLight,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: AppTextStyles.buttonMedium,
      ),
    );
  }

  static InputDecorationTheme _buildInputDecorationTheme() {
    return InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.textSecondary,
      ),
      floatingLabelStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.primaryLight,
      ),
      hintStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.textHint,
      ),
      counterStyle: AppTextStyles.caption.copyWith(
        color: AppColors.textFaint,
      ),
      errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
      prefixIconColor: AppColors.textHint,
      suffixIconColor: AppColors.textHint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  static CardThemeData _buildCardThemeData() {
    return CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.outline),
      ),
      color: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
    );
  }

  static DialogThemeData _buildDialogThemeData() {
    return DialogThemeData(
      backgroundColor: AppColors.surfaceDark,
      surfaceTintColor: AppColors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.outline),
      ),
      titleTextStyle: AppTextStyles.headlineSmall.copyWith(
        color: AppColors.onSurface,
      ),
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.onSurface,
      ),
    );
  }

  static BottomSheetThemeData _buildBottomSheetTheme() {
    return const BottomSheetThemeData(
      backgroundColor: AppColors.surfaceDark,
      surfaceTintColor: AppColors.transparent,
      modalBackgroundColor: AppColors.surfaceDark,
      modalBarrierColor: AppColors.overlay,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    );
  }

  static ChipThemeData _buildChipTheme() {
    return ChipThemeData(
      backgroundColor: AppColors.surfaceContainer,
      selectedColor: AppColors.primaryContainer,
      disabledColor: AppColors.surfaceContainerHigh,
      labelStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.onSurface,
      ),
      secondaryLabelStyle: AppTextStyles.labelMedium.copyWith(
        color: AppColors.primaryLight,
      ),
      side: const BorderSide(color: AppColors.outline),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  static BottomNavigationBarThemeData _buildBottomNavigationBarTheme() {
    return const BottomNavigationBarThemeData(
      backgroundColor: AppColors.surfaceDark,
      selectedItemColor: AppColors.primaryLight,
      unselectedItemColor: AppColors.textHint,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    );
  }

  static NavigationBarThemeData _buildNavigationBarTheme() {
    return NavigationBarThemeData(
      backgroundColor: AppColors.surfaceDark,
      indicatorColor: AppColors.primaryContainer,
      elevation: 0,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return AppTextStyles.labelSmall.copyWith(
          color: selected ? AppColors.primaryLight : AppColors.textHint,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? AppColors.primaryLight : AppColors.textHint,
        );
      }),
    );
  }

  static NavigationRailThemeData _buildNavigationRailTheme() {
    return NavigationRailThemeData(
      backgroundColor: AppColors.surfaceDark,
      indicatorColor: AppColors.primaryContainer,
      selectedIconTheme: const IconThemeData(color: AppColors.primary),
      unselectedIconTheme: const IconThemeData(color: AppColors.textHint),
      selectedLabelTextStyle: AppTextStyles.labelSmall.copyWith(
        color: AppColors.primaryLight,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelTextStyle: AppTextStyles.labelSmall.copyWith(
        color: AppColors.textHint,
      ),
    );
  }

  static SwitchThemeData _buildSwitchTheme() {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.textHint;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.primaryContainer
            : AppColors.gray800;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? AppColors.primary
            : AppColors.outline;
      }),
    );
  }

  static ProgressIndicatorThemeData _buildProgressIndicatorTheme() {
    return const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.gray200,
      circularTrackColor: AppColors.outlineVariant,
    );
  }

  static FloatingActionButtonThemeData _buildFloatingActionButtonTheme() {
    return const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onPrimary,
      elevation: 4,
      shape: CircleBorder(),
    );
  }

  static SnackBarThemeData _buildSnackBarTheme() {
    return SnackBarThemeData(
      backgroundColor: AppColors.surface,
      contentTextStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.onSurface,
      ),
      actionTextColor: AppColors.primaryLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      behavior: SnackBarBehavior.floating,
    );
  }

  static DividerThemeData _buildDividerTheme() {
    return const DividerThemeData(
      color: AppColors.outlineVariant,
      thickness: 1,
      space: 1,
    );
  }

  static IconThemeData _buildIconTheme() {
    return const IconThemeData(
      color: AppColors.onSurfaceVariant,
      size: 24,
    );
  }

  static IconThemeData _buildPrimaryIconTheme() {
    return const IconThemeData(
      color: AppColors.primary,
      size: 24,
    );
  }

  static ListTileThemeData _buildListTileTheme() {
    return const ListTileThemeData(
      iconColor: AppColors.textHint,
      textColor: AppColors.onSurface,
    );
  }

  static PopupMenuThemeData _buildPopupMenuTheme() {
    return PopupMenuThemeData(
      color: AppColors.surface,
      surfaceTintColor: AppColors.transparent,
      textStyle: AppTextStyles.bodyMedium.copyWith(
        color: AppColors.onSurface,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.outline),
      ),
    );
  }

  static TooltipThemeData _buildTooltipTheme() {
    return TooltipThemeData(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.outline),
      ),
      textStyle: AppTextStyles.caption.copyWith(color: AppColors.onSurface),
      waitDuration: const Duration(milliseconds: 500),
    );
  }

  static DatePickerThemeData _buildDatePickerTheme() {
    return const DatePickerThemeData(
      backgroundColor: AppColors.surfaceDark,
      surfaceTintColor: AppColors.transparent,
      headerBackgroundColor: AppColors.surfaceContainerHigh,
      headerForegroundColor: AppColors.onSurface,
      dividerColor: AppColors.outlineVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    );
  }

  static TextSelectionThemeData _buildTextSelectionTheme() {
    return const TextSelectionThemeData(
      cursorColor: AppColors.primary,
      selectionColor: AppColors.primaryContainer,
      selectionHandleColor: AppColors.primary,
    );
  }

  static ScrollbarThemeData _buildScrollbarTheme() {
    return ScrollbarThemeData(
      thumbColor: WidgetStateProperty.all(AppColors.gray300),
      radius: const Radius.circular(6),
      thickness: const WidgetStatePropertyAll<double>(6),
    );
  }
}
