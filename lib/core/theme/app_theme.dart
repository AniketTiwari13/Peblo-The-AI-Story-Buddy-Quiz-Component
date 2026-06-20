import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

/// Single source of truth for the app's visual theme.
/// Kid-friendly: rounded, colourful, playful.
abstract final class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.buddyPrimary,
          onPrimary: AppColors.textLight,
          secondary: AppColors.warningAmber,
          onSecondary: AppColors.textDark,
          error: AppColors.errorRed,
          onError: AppColors.textLight,
          surface: AppColors.surface,
          onSurface: AppColors.textDark,
        ),
        textTheme: GoogleFonts.quicksandTextTheme().copyWith(
          displayLarge: GoogleFonts.quicksand(
            fontSize: AppDimensions.fontSizeTitle,
            fontWeight: FontWeight.w900,
            color: AppColors.textDark,
          ),
          headlineMedium: GoogleFonts.quicksand(
            fontSize: AppDimensions.fontSizeXL,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
          titleLarge: GoogleFonts.quicksand(
            fontSize: AppDimensions.fontSizeL,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
          bodyLarge: GoogleFonts.quicksand(
            fontSize: AppDimensions.fontSizeM,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark,
            height: 1.6,
          ),
          bodyMedium: GoogleFonts.quicksand(
            fontSize: AppDimensions.fontSizeS,
            fontWeight: FontWeight.w500,
            color: AppColors.textMedium,
          ),
          labelLarge: GoogleFonts.quicksand(
            fontSize: AppDimensions.fontSizeM,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.buttonPrimary,
            foregroundColor: AppColors.buttonPrimaryText,
            minimumSize: const Size(
              AppDimensions.buttonMinWidth,
              AppDimensions.buttonHeight,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusXL),
            ),
            elevation: 6,
            shadowColor: AppColors.buttonPrimary.withValues(alpha: 0.45),
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.cardBackground,
          elevation: AppDimensions.cardElevation,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusL),
            side: const BorderSide(
              color: AppColors.cardBorder,
              width: AppDimensions.cardBorderWidth,
            ),
          ),
          shadowColor: AppColors.cardShadow,
        ),
        scaffoldBackgroundColor: AppColors.background,
      );
}
