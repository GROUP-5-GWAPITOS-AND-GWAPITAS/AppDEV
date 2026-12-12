import 'package:flutter/material.dart';

// Exact Colors from HTML
const Color primaryNavy = Color(0xFF001432);
const Color onPrimary = Color(0xFFFFFFFF);
const Color primaryHover = Color(0xFF061B39);
const Color primaryContainer = Color(0xFFECF0FF);
const Color accentOrange = Color(0xFFFD6C1A);
const Color accentOrangeHover = Color(0xFFE25B0E);
const Color accentOrangeSoft = Color(0xFFFFEDE7);
const Color accentOrangeText = Color(0xFFA33F00);
const Color successGreen = Color(0xFF15803D);
const Color successContainer = Color(0xFFE8F5EC);
const Color onSuccessContainer = Color(0xFF003916);
const Color warningColor = Color(0xFFA33F00);
const Color warningContainer = Color(0xFFFFEDE7);
const Color onWarningContainer = Color(0xFF7C2E00);
const Color errorColor = Color(0xFFBA1A1A);
const Color errorContainer = Color(0xFFFFDAD6);
const Color userBubbleBlue = Color(0xFF1D4ED8);
const Color bgBackground = Color(0xFFFBF9FC);
const Color onBackground = Color(0xFF1B1B1E);
const Color surfaceWhite = Color(0xFFFFFFFF);
const Color onSurfaceVariant = Color(0xFF5C5E65);
const Color surfaceContainer = Color(0xFFF2F0F3);
const Color surfaceContainerHigh = Color(0xFFE9E7EB);
const Color outlineVariant = Color(0xFFE1E2EB);

// Legacy colors (to prevent breaking other screens)
const Color textGray = Color(0xFF8E9098);

final ThemeData appTheme = ThemeData(
  primaryColor: primaryNavy,
  scaffoldBackgroundColor: bgBackground,
  fontFamily: 'Instrument Sans', // Ensure you add this font to pubspec.yaml
  appBarTheme: const AppBarTheme(
    backgroundColor: surfaceWhite,
    foregroundColor: primaryNavy,
    elevation: 0,
    centerTitle: false,
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(fontFamily: 'Red Hat Text', fontWeight: FontWeight.w700, color: primaryNavy),
    headlineMedium: TextStyle(fontFamily: 'Red Hat Text', fontWeight: FontWeight.w700, color: primaryNavy),
    titleMedium: TextStyle(fontFamily: 'Red Hat Text', fontWeight: FontWeight.w600, color: primaryNavy),
    bodyMedium: TextStyle(fontSize: 14, color: onBackground),
    bodySmall: TextStyle(fontSize: 13, color: onSurfaceVariant),
  ),
);