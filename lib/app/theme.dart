import 'package:material_ui/material_ui.dart';

/// Nilai dari `docs/DESAIN.md`.
abstract final class AppColors {
  static const backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1D2420), Color(0xFF111613), background],
    stops: [0, 0.46, 1],
  );
  static const background = Color(0xFF0C100E);

  static const card = Color(0xFF1C231F);
  static const cardInner = Color(0xFF29332D);
  static const sheet = Color(0xFF29332D);
  static const smallButton = Color(0xFF2A332D);
  static const field = Color(0xFF111613);
  static const cardBorder = Color(0x14FFFFFF);
  static const buttonBorder = Color(0x24FFFFFF);
  static const scrim = Color(0xAD060907);
  static const sheetBorder = Color(0x29FFFFFF);
  static const circleButton = Color(0x0DFFFFFF);
  static const segment = Color(0x0AFFFFFF);
  static const optionBorder = Color(0x1AFFFFFF);

  /// Teks dan tombol di atas gambar gunung.
  static const onScenery = Color(0xFFDDE3D8);
  static const sceneryButton = Color(0x9E0C100E);

  static const text = Color(0xFFF2F4EF);
  static const textSecondary = Color(0xFFB7C0B7);
  static const textMuted = Color(0xFFA9B3AA);
  static const placeholder = Color(0xFF8B968D);

  static const navbar = Color(0xE6262E29);
  static const navIcon = Color(0xFFC3CBC3);
  static const tabSelected = Color(0xFF4B5A50);
  static const tabSelectedBorder = Color(0x33FFFFFF);

  static const danger = Color(0xFFC94438);
  static const dangerCircle = Color(0xFF4A2521);
  static const dangerIcon = Color(0xFFFFB4A8);
  static const onDanger = Color(0xFFFFFFFF);

  static const habit = Color(0xFF65A848);
  static const onHabit = Color(0xFF0C100E);
  static const habitCircle = Color(0xFF2F4A27);
  static const habitIcon = Color(0xFFB9E59B);
  static const habitSelected = Color(0xFF36552B);
  static const habitSelectedBorder = Color(0xFF7DBB5C);
  static const habitBar = Color(0xFF6DB24E);
  static const habitHold = Color(0xFF34453A);
  static const habitDot = Color(0xFFA9E584);

  /// Tingkat warna kalender 0 sampai 5.
  static const calendarLevels = [
    Color(0xFF29332D),
    Color(0xFF2B4427),
    Color(0xFF365C2D),
    Color(0xFF457A37),
    Color(0xFF6DB24E),
    Color(0xFFA9E584),
  ];
  static const checkRing = Color(0xFF6B776F);

  /// Api streak tingkat 1 sampai 4.
  static const flames = [
    (outer: Color(0xFF457A37), inner: Color(0xFF6DB24E), glow: null),
    (outer: Color(0xFF5C9A41), inner: Color(0xFFA9E584), glow: null),
    (
      outer: Color(0xFF6DB24E),
      inner: Color(0xFFC9F2AE),
      glow: Color(0xB36DB24E),
    ),
    (
      outer: Color(0xFFA9E584),
      inner: Color(0xFFE4FBD3),
      glow: Color(0xFF8FDB63),
    ),
  ];
  static const flameHeart = Color(0xFFFFFFFF);
  static const flameSpark = Color(0xFFD3F5BC);

  static const journal = Color(0xFFE9B44C);
  static const onJournal = Color(0xFF1A1408);
  static const journalCircle = Color(0xFF40331B);
  static const journalIcon = Color(0xFFF7DDA6);
  static const journalAccent = Color(0xFFF0C368);
  static const journalText = Color(0xFFDDE3D8);
  static const journalNote = Color(0xFF3D2F10);
  static const moodLine = Color(0x8CE9B44C);
  static const moodDot = Color(0xFFF6CF7C);
  static const chartGrid = Color(0x12FFFFFF);

  static const sleep = Color(0xFF8DB4E2);
  static const onSleep = Color(0xFF0F1A27);
  static const sleepCircle = Color(0xFF22354A);
  static const sleepIcon = Color(0xFFB4D0F0);
  static const sleepBar = Color(0xFF54779F);
  static const sleepBarSelected = Color(0xFFA9CBF2);
  static const dialArc = Color(0xFF6E98CB);
  static const dialTick = Color(0xFF66736A);
  static const dialMoon = Color(0xFF1C2E42);
  static const dialWake = Color(0xFFF6CF7C);
  static const dialSun = Color(0xFF3A2A08);
  static const sleepTrack = Color(0xFF2C3631);
  static const sleepSelected = Color(0xFF2D4865);
  static const sleepSelectedBorder = Color(0xFF8DB4E2);

  static const habitAction = Color(0xFFCDEFB6);

  // Contoh mode terang di Pengaturan.
  static const lightCard = Color(0xFFC9D0C7);
  static const lightBar = Color(0xFF457A37);

  static const switchOn = Color(0xFF5C9A41);
  static const switchOff = Color(0xFF59645C);
}

abstract final class AppRadius {
  static const card = 24.0;
  static const listCard = 22.0;
  static const editor = 26.0;
  static const field = 18.0;
  static const smallField = 14.0;
  static const dayButton = 16.0;
  static const dayCell = 10.0;
  static const sheet = 32.0;
  static const startImage = 44.0;
}

/// Kalimat pendek di tampilan kosong dan lembar konfirmasi.
final paragraphStyle = _text(
  15,
  22,
  FontWeight.w400,
).copyWith(color: AppColors.textSecondary);

ThemeData buildTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    fontFamily: 'Red Hat Display',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.habit,
      onPrimary: AppColors.onHabit,
      primaryContainer: AppColors.habitSelected,
      onPrimaryContainer: AppColors.text,
      secondary: AppColors.journal,
      onSecondary: AppColors.onJournal,
      tertiary: AppColors.sleep,
      onTertiary: AppColors.onSleep,
      error: AppColors.danger,
      onError: AppColors.text,
      surface: AppColors.card,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.buttonBorder,
      outlineVariant: AppColors.cardBorder,
      scrim: AppColors.scrim,
    ),
    textTheme: TextTheme(
      // Nama aplikasi di layar Mulai
      displayLarge: _text(40, 46, FontWeight.w700),
      // Angka besar
      // Nama aplikasi di layar Mulai
      displayMedium: _text(
        40,
        46,
        FontWeight.w700,
      ).copyWith(letterSpacing: -0.5),
      headlineLarge: _text(30, 36, FontWeight.w700),
      // Judul halaman tab
      headlineMedium: _text(26, 32, FontWeight.w700),
      // Pertanyaan di Tulis jurnal
      displaySmall: _text(24, 30, FontWeight.w700),
      // Judul kartu bulan
      headlineSmall: _text(18, 23, FontWeight.w700),
      // Judul lembar, sapaan, judul layar
      titleLarge: _text(20, 25, FontWeight.w600),
      // Judul baris, tombol
      titleMedium: _text(16, 20, FontWeight.w600),
      // Judul pilihan, tombol di lembar
      titleSmall: _text(15, 20, FontWeight.w600),
      // Isi jurnal
      bodyLarge: _text(17, 27, FontWeight.w400),
      // Keterangan
      bodyMedium: _text(13, 18, FontWeight.w400),
      // Label
      labelLarge: _text(14, 18, FontWeight.w600),
      // Label grafik
      labelSmall: _text(12, 16, FontWeight.w400),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: filledStyle(AppColors.habit, AppColors.onHabit),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: AppColors.card,
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.buttonBorder),
        textStyle: _text(15, 20, FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.card,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14.5,
      ),
      hintStyle: const TextStyle(color: AppColors.placeholder),
      enabledBorder: fieldBorder(AppRadius.field, AppColors.buttonBorder),
      focusedBorder: fieldBorder(
        AppRadius.field,
        AppColors.habitSelectedBorder,
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppColors.text),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.switchOn
            : AppColors.switchOff,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      // Ikon kosong membuat bulatan sama besar saat mati dan menyala.
      thumbIcon: const WidgetStatePropertyAll(Icon(null)),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.sheet,
      contentTextStyle: TextStyle(
        fontFamily: 'Red Hat Display',
        color: AppColors.text,
      ),
    ),
  );
}

/// Tombol utama 60 dengan warna fiturnya.
ButtonStyle filledStyle(Color background, Color foreground) =>
    FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(60),
      backgroundColor: background,
      foregroundColor: foreground,
      disabledBackgroundColor: background.withValues(alpha: 0.45),
      disabledForegroundColor: foreground,
      textStyle: _text(16, 20, FontWeight.w700),
    );

OutlineInputBorder fieldBorder(double radius, Color color) =>
    OutlineInputBorder(
      gapPadding: 0,
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color),
    );

TextStyle _text(double size, double lineHeight, FontWeight weight) => TextStyle(
  fontSize: size,
  height: lineHeight / size,
  fontWeight: weight,
  letterSpacing: 0,
  fontFamily: 'Red Hat Display',
  color: AppColors.text,
);
