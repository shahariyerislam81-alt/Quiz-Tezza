import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF1E5EFF);
  static const Color primaryDark = Color(0xFF0B3AB8);
  static const Color background = Color(0xFFF5F8FF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE1E8F8);
  static const Color text = Color(0xFF0F1B3D);
  static const Color textSoft = Color(0xFF5B6788);
  static const Color tint = Color(0xFFE8EFFF);
  static const Color correct = Color(0xFF1E5EFF);
  static const Color correctBg = Color(0xFFE8EFFF);
  static const Color wrong = Color(0xFFE53935);
  static const Color wrongBg = Color(0xFFFDECEA);
}

class ThemeController {
  static ThemeData build() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      surface: AppColors.background,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static BoxDecoration cardBox({Color? color, Color? border}) {
    return BoxDecoration(
      color: color ?? AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: border ?? AppColors.border, width: 1.2),
    );
  }
}

class DiamondChip extends StatelessWidget {
  final int value;
  const DiamondChip({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.diamond_outlined,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
