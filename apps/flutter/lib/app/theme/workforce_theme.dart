import 'package:flutter/material.dart';

class WorkforceTheme {
  static const forest = Color(0xff146b61);
  static const forestDeep = Color(0xff114d46);
  static const mint = Color(0xffddf1ed);
  static const mutedInk = Color(0xff516661);

  static ThemeData light() => _theme(Brightness.light);
  static ThemeData dark() => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xff2e9986),
          brightness: brightness,
        ).copyWith(
          surface: dark ? const Color(0xff152422) : const Color(0xfff5faf9),
          primary: dark ? const Color(0xffb9eee4) : const Color(0xff146b61),
        );
    final glass = dark ? const Color(0xb3213632) : const Color(0xcfffffff);
    final line = BorderSide(
      color: dark ? const Color(0xff34534d) : const Color(0xffcfe0dc),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: line,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final input = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: line,
    );
    final button = ButtonStyle(
      shape: WidgetStatePropertyAll(buttonShape),
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18),
      ),
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -1.2,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -.7,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.45),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: glass,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: Border(bottom: line),
        centerTitle: false,
        toolbarHeight: 66,
        titleSpacing: 20,
        titleTextStyle: base.textTheme.titleMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: glass,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 5),
        shape: shape,
        clipBehavior: Clip.antiAlias,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: glass,
        border: input,
        enabledBorder: input,
        focusedBorder: input.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: button.copyWith(
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.primary.withValues(alpha: .45)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => scheme.primary.withValues(
              alpha: states.contains(WidgetState.disabled) ? .10 : .23,
            ),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: .38)
                : scheme.primary,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button.copyWith(
          side: WidgetStatePropertyAll(line),
          backgroundColor: WidgetStatePropertyAll(glass),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: button.copyWith(
          backgroundColor: WidgetStatePropertyAll(glass),
          side: WidgetStatePropertyAll(line),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: button),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(glass),
          side: WidgetStatePropertyAll(line),
          shape: WidgetStatePropertyAll(buttonShape),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      ),
      dividerTheme: DividerThemeData(color: line.color, space: 24),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        shape: shape,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        shape: shape,
      ),
      popupMenuTheme: PopupMenuThemeData(color: scheme.surface, shape: shape),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(scheme.surface),
          shape: WidgetStatePropertyAll(shape),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: glass,
        side: line,
        shape: buttonShape,
      ),
      tabBarTheme: TabBarThemeData(
        dividerColor: line.color,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: ShapeDecoration(
          color: scheme.primary.withValues(alpha: .16),
          shape: buttonShape.copyWith(side: line),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape,
      ),
    );
  }
}
