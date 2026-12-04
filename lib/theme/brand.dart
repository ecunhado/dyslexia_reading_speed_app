import 'package:material_ui/material_ui.dart';

/// Colours and typefaces of clinicadedislexia.com.
abstract final class Brand {
  // Website interface colours.
  static const navy = Color(0xFF042938); // statistics band and footer block
  static const navySoft = Color(0xFF0B3C51);
  static const blueDeep = Color(0xFF0480C3);
  static const blueDark = Color(0xFF008FD0);
  static const blue = Color(0xFF00A4EF);
  static const blueLight = Color(0xFF2AB6F6);
  static const ink = Color(0xFF161616);
  static const slate = Color(0xFF5F727F);
  static const mist = Color(0xFF99A9B5);
  static const line = Color(0xFFDFE5E8);
  static const cloud = Color(0xFFF4F6F7);

  // Illustration colours.
  static const peach = Color(0xFFFBEFE6); // hero background
  static const peachDeep = Color(0xFFF2E0D3);
  static const orange = Color(0xFFF08757);
  static const pink = Color(0xFFF3969C);
  static const sun = Color(0xFFFDCF64);
  static const lime = Color(0xFFCCD57B);
  static const sky = Color(0xFF8FBBE5);

  // Tints used on keys and status messages.
  static const pinkWash = Color(0xFFFDECEE);
  static const pinkInk = Color(0xFFB83A4B);
  static const blueWash = Color(0xFFE3F4FD);

  static const displayFont = 'Montserrat';
  static const bodyFont = 'SourceSans3';
}

abstract final class BrandAssets {
  static const logo = 'assets/images/logo.png';
  static const logoAspectRatio = 492 / 161;
  static const sun = 'assets/images/char_sun.png';
  static const reader = 'assets/images/char_reader.png';
  static const magnifier = 'assets/images/char_magnifier.png';
  static const glasses = 'assets/images/char_glasses.png';
  static const group = 'assets/images/characters_group.png';
}

/// Montserrat, used for titles, numbers and buttons.
TextStyle displayStyle(
  double size, {
  FontWeight weight = FontWeight.w700,
  Color? color,
  double? letterSpacing,
  double? height,
  bool tabularFigures = false,
}) {
  return TextStyle(
    fontFamily: Brand.displayFont,
    fontSize: size,
    fontWeight: weight,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
    fontFeatures: tabularFigures ? const [FontFeature.tabularFigures()] : null,
  );
}

/// Source Sans, used for running text.
TextStyle bodyStyle(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color? color,
  double? height,
}) {
  return TextStyle(
    fontFamily: Brand.bodyFont,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
  );
}

ThemeData buildBrandTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Brand.blue).copyWith(
    primary: Brand.blueDark,
    onPrimary: Colors.white,
    secondary: Brand.navy,
    onSecondary: Colors.white,
    surface: Colors.white,
    onSurface: Brand.ink,
    error: Brand.pinkInk,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: Brand.bodyFont,
    scaffoldBackgroundColor: Brand.peach,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: Brand.ink,
      displayColor: Brand.navy,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Brand.navy,
      contentTextStyle: bodyStyle(
        15.5,
        weight: FontWeight.w600,
        color: Colors.white,
      ),
      actionTextColor: Brand.sun,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Brand.navy,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: bodyStyle(13.5, weight: FontWeight.w600, color: Colors.white),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Brand.peach,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Brand.mist,
      constraints: BoxConstraints(maxWidth: 560),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: bodyStyle(15.5, weight: FontWeight.w600, color: Brand.navy),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: Brand.navy),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Brand.blueDark,
        textStyle: displayStyle(14, weight: FontWeight.w700),
      ),
    ),
  );
}
