// Tema do Trilho, identidade "sinal verde": verde de ação sobre noite
// (escuro, padrão) ou sobre papel (claro), cores chapadas e muito respiro.
// As cores ficam numa ThemeExtension para as telas lerem `context.colors` e
// funcionarem nos dois temas. Os valores vêm de `trilho_colors.dart`.
import 'package:material_ui/material_ui.dart';

import '../domain/priority.dart';
import 'trilho_colors.dart';

export 'trilho_colors.dart';

/// Paleta de um dos temas. Use `context.colors` nas telas.
@immutable
class TrilhoColors extends ThemeExtension<TrilhoColors> {
  const TrilhoColors({
    required this.background,
    required this.surface,
    required this.surfaceHigh,
    required this.surfaceHighest,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.textSecondary,
    required this.textFaint,
    required this.accent,
    required this.accentStrong,
    required this.accentSoft,
    required this.onAccent,
    required this.error,
    required this.errorSoft,
    required this.warning,
    required this.warningSoft,
    required this.success,
    required this.info,
    required this.infoSoft,
  });

  final Color background;
  final Color surface;
  final Color surfaceHigh;
  final Color surfaceHighest;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color textSecondary;
  final Color textFaint;

  /// Sinal verde: ação principal, seleção e "feito".
  final Color accent;
  final Color accentStrong;

  /// Fundo suave do verde (aba ativa, chip selecionado).
  final Color accentSoft;

  /// Texto sobre o destaque.
  final Color onAccent;
  final Color error;
  final Color errorSoft;
  final Color warning;
  final Color warningSoft;

  /// Igual ao destaque: concluir é o "siga".
  final Color success;
  final Color info;
  final Color infoSoft;

  static final dark = _from(PaletaTrilho.escuro);
  static final light = _from(PaletaTrilho.claro);

  static TrilhoColors _from(
    ({
      Color background,
      Color surface,
      Color surfaceHigh,
      Color surfaceHighest,
      Color border,
      Color borderStrong,
      Color text,
      Color textSecondary,
      Color textFaint,
      Color accent,
      Color accentStrong,
      Color accentSoft,
      Color onAccent,
      Color warning,
      Color warningSoft,
      Color error,
      Color errorSoft,
      Color info,
      Color infoSoft,
    })
    p,
  ) => TrilhoColors(
    background: p.background,
    surface: p.surface,
    surfaceHigh: p.surfaceHigh,
    surfaceHighest: p.surfaceHighest,
    border: p.border,
    borderStrong: p.borderStrong,
    text: p.text,
    textSecondary: p.textSecondary,
    textFaint: p.textFaint,
    accent: p.accent,
    accentStrong: p.accentStrong,
    accentSoft: p.accentSoft,
    onAccent: p.onAccent,
    error: p.error,
    errorSoft: p.errorSoft,
    warning: p.warning,
    warningSoft: p.warningSoft,
    success: p.accent,
    info: p.info,
    infoSoft: p.infoSoft,
  );

  @override
  TrilhoColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceHigh,
    Color? surfaceHighest,
    Color? border,
    Color? borderStrong,
    Color? text,
    Color? textSecondary,
    Color? textFaint,
    Color? accent,
    Color? accentStrong,
    Color? accentSoft,
    Color? onAccent,
    Color? error,
    Color? errorSoft,
    Color? warning,
    Color? warningSoft,
    Color? success,
    Color? info,
    Color? infoSoft,
  }) => TrilhoColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceHigh: surfaceHigh ?? this.surfaceHigh,
    surfaceHighest: surfaceHighest ?? this.surfaceHighest,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    text: text ?? this.text,
    textSecondary: textSecondary ?? this.textSecondary,
    textFaint: textFaint ?? this.textFaint,
    accent: accent ?? this.accent,
    accentStrong: accentStrong ?? this.accentStrong,
    accentSoft: accentSoft ?? this.accentSoft,
    onAccent: onAccent ?? this.onAccent,
    error: error ?? this.error,
    errorSoft: errorSoft ?? this.errorSoft,
    warning: warning ?? this.warning,
    warningSoft: warningSoft ?? this.warningSoft,
    success: success ?? this.success,
    info: info ?? this.info,
    infoSoft: infoSoft ?? this.infoSoft,
  );

  @override
  TrilhoColors lerp(TrilhoColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TrilhoColors(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceHigh: l(surfaceHigh, other.surfaceHigh),
      surfaceHighest: l(surfaceHighest, other.surfaceHighest),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      text: l(text, other.text),
      textSecondary: l(textSecondary, other.textSecondary),
      textFaint: l(textFaint, other.textFaint),
      accent: l(accent, other.accent),
      accentStrong: l(accentStrong, other.accentStrong),
      accentSoft: l(accentSoft, other.accentSoft),
      onAccent: l(onAccent, other.onAccent),
      error: l(error, other.error),
      errorSoft: l(errorSoft, other.errorSoft),
      warning: l(warning, other.warning),
      warningSoft: l(warningSoft, other.warningSoft),
      success: l(success, other.success),
      info: l(info, other.info),
      infoSoft: l(infoSoft, other.infoSoft),
    );
  }
}

extension TrilhoThemeContext on BuildContext {
  TrilhoColors get colors => Theme.of(this).extension<TrilhoColors>() ?? TrilhoColors.dark;

  /// Cor da prioridade no tema atual (coral, âmbar, azul, neutro).
  Color priority(Priority p) => priorityColor(p, Theme.of(this).brightness);
}

/// Cores das prioridades (coral, âmbar, azul, neutro), em tons próprios para
/// cada tema. Sempre exibidas com rótulo.
Color priorityColor(Priority p, [Brightness brightness = Brightness.dark]) {
  final list = brightness == Brightness.dark ? PaletaTrilho.prioridadeEscuro : PaletaTrilho.prioridadeClaro;
  return list[p.value - 1];
}

const tabular = [FontFeature.tabularFigures()];

/// Duração padrão das animações (a especificação pede até 250 ms).
const shortAnimation = Duration(milliseconds: 200);

/// Estilo para números grandes (Space Grotesk, algarismos tabulares).
TextStyle numberStyle(BuildContext context, double size, {Color? color, FontWeight weight = FontWeight.w600}) =>
    TextStyle(
      fontFamily: headingFont,
      fontSize: size,
      fontWeight: weight,
      color: color ?? context.colors.text,
      fontFeatures: tabular,
      letterSpacing: size >= 24 ? -0.5 : 0,
      height: 1.1,
    );

/// Rótulo de seção pequeno dentro das listas ("ATRASADAS", "HOJE"): o único
/// lugar com caixa alta.
TextStyle sectionLabelStyle(BuildContext context) => TextStyle(
  fontFamily: bodyFont,
  fontSize: 11.5,
  fontWeight: FontWeight.w600,
  letterSpacing: 1.0,
  color: context.colors.textSecondary,
);

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? TrilhoColors.dark : TrilhoColors.light;

  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.accent,
    onPrimary: c.onAccent,
    primaryContainer: c.accentSoft,
    onPrimaryContainer: dark ? c.accentStrong : c.accent,
    secondary: c.accent,
    onSecondary: c.onAccent,
    secondaryContainer: c.accentSoft,
    onSecondaryContainer: dark ? c.accentStrong : c.accent,
    tertiary: c.info,
    onTertiary: c.onAccent,
    tertiaryContainer: c.infoSoft,
    onTertiaryContainer: c.info,
    error: c.error,
    onError: dark ? c.onAccent : Colors.white,
    errorContainer: c.errorSoft,
    onErrorContainer: c.error,
    surface: c.background,
    onSurface: c.text,
    onSurfaceVariant: c.textSecondary,
    surfaceDim: c.background,
    surfaceBright: c.surfaceHigh,
    surfaceContainerLowest: c.background,
    surfaceContainerLow: c.surface,
    surfaceContainer: c.surface,
    surfaceContainerHigh: c.surfaceHigh,
    surfaceContainerHighest: c.surfaceHighest,
    outline: c.borderStrong,
    outlineVariant: c.border,
    inverseSurface: c.text,
    onInverseSurface: c.background,
    inversePrimary: c.accentStrong,
    shadow: Colors.black,
    scrim: Colors.black,
    surfaceTint: Colors.transparent,
  );

  TextStyle h(double size, [FontWeight w = FontWeight.w600]) => TextStyle(
    fontFamily: headingFont,
    fontSize: size,
    fontWeight: w,
    color: c.text,
    letterSpacing: size >= 24 ? -0.5 : 0,
    height: 1.15,
  );
  TextStyle b(double size, [FontWeight w = FontWeight.w400, Color? color]) =>
      TextStyle(fontFamily: bodyFont, fontSize: size, fontWeight: w, color: color ?? c.text);

  final textTheme = TextTheme(
    displayLarge: h(56),
    displayMedium: h(44),
    displaySmall: h(36),
    headlineLarge: h(32),
    headlineMedium: h(28),
    headlineSmall: h(24),
    titleLarge: h(20),
    titleMedium: b(16, FontWeight.w500),
    titleSmall: b(14, FontWeight.w500),
    bodyLarge: b(16),
    bodyMedium: b(14),
    bodySmall: b(12.5, FontWeight.w400, c.textSecondary),
    labelLarge: b(14, FontWeight.w600),
    labelMedium: b(12.5, FontWeight.w500),
    labelSmall: b(11.5, FontWeight.w500, c.textSecondary),
  );

  RoundedRectangleBorder rounded(double r, [BorderSide side = BorderSide.none]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(r), side: side);
  OutlineInputBorder input([BorderSide side = BorderSide.none]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: side);
  bool sel(Set<WidgetState> s) => s.contains(WidgetState.selected);

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    extensions: [c],
    scaffoldBackgroundColor: c.background,
    canvasColor: c.background,
    fontFamily: bodyFont,
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      foregroundColor: c.text,
      centerTitle: false,
      toolbarHeight: 64,
      titleSpacing: 20,
      titleTextStyle: h(30),
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: rounded(20, dark ? BorderSide.none : BorderSide(color: c.border)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: c.accentSoft,
      indicatorShape: rounded(12),
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(size: 22, color: sel(s) ? c.accent : c.textFaint),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => b(11.5, sel(s) ? FontWeight.w600 : FontWeight.w500, sel(s) ? c.text : c.textFaint),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: c.accent,
      foregroundColor: c.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: rounded(18),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.surfaceHigh,
        disabledForegroundColor: c.textFaint,
        minimumSize: const Size(48, 52),
        shape: rounded(16),
        textStyle: b(15, FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: c.text,
        minimumSize: const Size(48, 52),
        side: BorderSide(color: c.borderStrong),
        shape: rounded(16),
        textStyle: b(15, FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: c.accent,
        minimumSize: const Size(48, 48),
        shape: rounded(12),
        textStyle: b(14, FontWeight.w600),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: c.text, minimumSize: const Size(48, 48)),
    ),
    chipTheme: ChipThemeData(
      color: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return c.surface;
        return sel(s) ? c.accentSoft : c.surfaceHigh;
      }),
      backgroundColor: c.surfaceHigh,
      selectedColor: c.accentSoft,
      disabledColor: c.surface,
      labelStyle: b(
        13.5,
        FontWeight.w500,
      ).copyWith(color: WidgetStateColor.resolveWith((s) => sel(s) ? c.accent : c.text)),
      secondaryLabelStyle: b(13.5, FontWeight.w600, c.accent),
      checkmarkColor: c.accent,
      iconTheme: IconThemeData(color: c.textSecondary, size: 18),
      side: BorderSide.none,
      shape: rounded(10),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surfaceHigh,
      labelStyle: b(14, FontWeight.w400, c.textSecondary),
      floatingLabelStyle: b(14, FontWeight.w500, c.accent),
      hintStyle: b(14, FontWeight.w400, c.textFaint),
      prefixIconColor: c.textSecondary,
      suffixIconColor: c.textSecondary,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: input(),
      enabledBorder: input(),
      disabledBorder: input(),
      focusedBorder: input(BorderSide(color: c.accent, width: 1.5)),
      errorBorder: input(BorderSide(color: c.error)),
      focusedErrorBorder: input(BorderSide(color: c.error, width: 1.5)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.accent,
      selectionColor: c.accent.withValues(alpha: 0.3),
      selectionHandleColor: c.accent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.text,
      contentTextStyle: b(14, FontWeight.w500, c.background),
      actionTextColor: dark ? PaletaTrilho.claro.accent : PaletaTrilho.escuro.accent,
      shape: rounded(14),
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: rounded(24),
      titleTextStyle: h(22),
      contentTextStyle: b(15, FontWeight.w400, c.textSecondary),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      modalBackgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: c.borderStrong,
      dragHandleSize: const Size(36, 4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      shape: rounded(14),
      textStyle: b(14),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(c.surfaceHigh),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        shape: WidgetStatePropertyAll(rounded(14)),
      ),
    ),
    dividerTheme: DividerThemeData(color: c.border, space: 1, thickness: 1),
    listTileTheme: ListTileThemeData(
      iconColor: c.textSecondary,
      titleTextStyle: b(15.5, FontWeight.w500),
      subtitleTextStyle: b(13, FontWeight.w400, c.textSecondary),
      minVerticalPadding: 12,
      shape: rounded(14),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      iconColor: c.textSecondary,
      collapsedIconColor: c.textSecondary,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.accent,
      linearTrackColor: c.surfaceHighest,
      circularTrackColor: c.surfaceHighest,
      linearMinHeight: 6,
      borderRadius: BorderRadius.circular(3),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : Colors.transparent),
      checkColor: WidgetStatePropertyAll(c.onAccent),
      side: WidgetStateBorderSide.resolveWith(
        (s) => sel(s) ? BorderSide(color: c.accent, width: 2) : BorderSide(color: c.borderStrong, width: 2),
      ),
      shape: rounded(7),
    ),
    radioTheme: RadioThemeData(fillColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : c.borderStrong)),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.onAccent : c.textSecondary),
      trackColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : c.surfaceHighest),
      trackOutlineColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : c.borderStrong),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.surfaceHighest : c.surface),
        foregroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.text : c.textSecondary),
        iconColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.text : c.textSecondary),
        textStyle: WidgetStatePropertyAll(b(13.5, FontWeight.w600)),
        side: WidgetStatePropertyAll(BorderSide(color: c.surface, width: 3)),
        shape: WidgetStatePropertyAll(rounded(12)),
        minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
        overlayColor: WidgetStatePropertyAll(c.text.withValues(alpha: 0.06)),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(color: c.text, borderRadius: BorderRadius.circular(8)),
      textStyle: b(12.5, FontWeight.w500, c.background),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: rounded(24),
      headerBackgroundColor: c.surface,
      headerForegroundColor: c.text,
      headerHeadlineStyle: h(28),
      weekdayStyle: b(12.5, FontWeight.w500, c.textFaint),
      dayStyle: b(14, FontWeight.w500),
      todayForegroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.onAccent : c.accent),
      todayBackgroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : Colors.transparent),
      todayBorder: BorderSide(color: c.accent),
      dayForegroundColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.disabled)) return c.textFaint;
        return sel(s) ? c.onAccent : c.text;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : Colors.transparent),
      yearForegroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.onAccent : c.text),
      yearBackgroundColor: WidgetStateProperty.resolveWith((s) => sel(s) ? c.accent : Colors.transparent),
      rangeSelectionBackgroundColor: c.accentSoft,
      dividerColor: c.border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceHigh,
        border: input(),
        enabledBorder: input(),
        focusedBorder: input(BorderSide(color: c.accent, width: 1.5)),
      ),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.textSecondary),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.accent),
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: c.surface,
      elevation: 0,
      shape: rounded(24),
      hourMinuteColor: WidgetStateColor.resolveWith((s) => sel(s) ? c.accentSoft : c.surfaceHigh),
      hourMinuteTextColor: WidgetStateColor.resolveWith((s) => sel(s) ? c.accent : c.text),
      hourMinuteShape: rounded(14),
      dayPeriodColor: WidgetStateColor.resolveWith((s) => sel(s) ? c.accentSoft : Colors.transparent),
      dayPeriodTextColor: WidgetStateColor.resolveWith((s) => sel(s) ? c.accent : c.textSecondary),
      dayPeriodBorderSide: BorderSide(color: c.borderStrong),
      dialBackgroundColor: c.surfaceHigh,
      dialHandColor: c.accent,
      dialTextColor: WidgetStateColor.resolveWith((s) => sel(s) ? c.onAccent : c.text),
      entryModeIconColor: c.textSecondary,
      helpTextStyle: b(12.5, FontWeight.w600, c.textSecondary),
      cancelButtonStyle: TextButton.styleFrom(foregroundColor: c.textSecondary),
      confirmButtonStyle: TextButton.styleFrom(foregroundColor: c.accent),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceHigh,
        border: input(),
        enabledBorder: input(),
        focusedBorder: input(BorderSide(color: c.accent, width: 1.5)),
      ),
    ),
  );
}
