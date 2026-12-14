import 'package:flutter/material.dart';

// Legacy / existing color constants preserved for full backward compatibility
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
const Color bgBackground = Color(0xFFF7F8FC);
const Color onBackground = Color(0xFF1B1B21);
const Color surfaceWhite = Color(0xFFFFFFFF);
const Color onSurfaceVariant = Color(0xFF454651);
const Color surfaceContainer = Color(0xFFEFEDF5);
const Color surfaceContainerHigh = Color(0xFFE9E7EF);
const Color outlineVariant = Color(0xFFD5D8E4);
const Color textGray = Color(0xFF8E9098);

/// Exact color tokens replicated from the SkillShare HTML Tailwind configuration.
class SkillShareColors {
  SkillShareColors._();

  static const Color brandCoral = Color(0xFFE11D48);
  static const Color onBrandCoral = Color(0xFFFFFFFF);
  static const Color footerBg = Color(0xFF1D253E);
  static const Color onFooter = Color(0xFFE2E8F0);
  static const Color footerMuted = Color(0xFF94A3B8);

  static const Color success = Color(0xFF15803D);
  static const Color onSuccess = Color(0xFFFFFFFF);
  static const Color successContainer = Color(0xFFDCFCE7);
  static const Color onSuccessContainer = Color(0xFF166534);

  static const Color tagMintBg = Color(0xFFE6F7F2);
  static const Color tagMintText = Color(0xFF0F766E);
  static const Color tagBlueBg = Color(0xFFEEF2FF);
  static const Color tagBlueText = Color(0xFF3730A3);
  static const Color tagRoseBg = Color(0xFFFDF2F8);
  static const Color tagRoseText = Color(0xFFBE185D);

  static const Color lightPrimary = Color(0xFF102175);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF2B3A8C);
  static const Color lightSecondary = Color(0xFF575C7E);
  static const Color lightSecondaryContainer = Color(0xFFD0D5FD);
  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF93000A);

  static const Color lightBackground = Color(0xFFF7F8FC);
  static const Color lightOnBackground = Color(0xFF1B1B21);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF5F2FA);
  static const Color lightSurfaceContainer = Color(0xFFEFEDF5);
  static const Color lightSurfaceContainerHigh = Color(0xFFE9E7EF);
  static const Color lightOnSurface = Color(0xFF1B1B21);
  static const Color lightSurfaceVariant = Color(0xFFE2E1EF);
  static const Color lightOnSurfaceVariant = Color(0xFF454651);
  static const Color lightOutline = Color(0xFF767683);
  static const Color lightOutlineVariant = Color(0xFFD5D8E4);
  static const Color lightScrim = Color(0xFF000000);
}

/// Spacing tokens matching Tailwind's gutter-xs through section.
class SkillShareSpacing {
  SkillShareSpacing._();

  static const double gutterXs = 4.0;
  static const double gutterSm = 8.0;
  static const double gutterMd = 16.0;
  static const double gutterLg = 24.0;
  static const double gutterXl = 32.0;
  static const double section = 40.0;
}

/// Border radius tokens matching the HTML design system.
class SkillShareRadius {
  SkillShareRadius._();

  static const double sm = 6.0;
  static const double regular = 10.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double full = 9999.0;
}

/// Typography tokens matching Wix Madefor Display and Instrument Sans.
class SkillShareTextStyles {
  SkillShareTextStyles._();

  static const String displayFont = 'Wix Madefor Display';
  static const String bodyFont = 'Instrument Sans';

  static const TextStyle headlineLg = TextStyle(
    fontFamily: displayFont,
    fontSize: 24,
    height: 32 / 24,
    letterSpacing: -0.25,
    fontWeight: FontWeight.w700,
    color: SkillShareColors.lightOnSurface,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: displayFont,
    fontSize: 20,
    height: 28 / 20,
    letterSpacing: -0.15,
    fontWeight: FontWeight.w700,
    color: SkillShareColors.lightOnSurface,
  );

  static const TextStyle titleLg = TextStyle(
    fontFamily: displayFont,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    color: SkillShareColors.lightPrimary,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: bodyFont,
    fontSize: 15,
    height: 22 / 15,
    fontWeight: FontWeight.w600,
    color: SkillShareColors.lightOnSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    height: 21 / 14,
    fontWeight: FontWeight.w400,
    color: SkillShareColors.lightOnSurfaceVariant,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: bodyFont,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w400,
    color: SkillShareColors.lightOnSurfaceVariant,
  );

  static const TextStyle labelLg = TextStyle(
    fontFamily: bodyFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w600,
    color: SkillShareColors.lightOnSurface,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: bodyFont,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
    color: SkillShareColors.lightOnSurface,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: bodyFont,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
    color: SkillShareColors.lightOnSurfaceVariant,
  );
}

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  primaryColor: SkillShareColors.lightPrimary,
  scaffoldBackgroundColor: SkillShareColors.lightBackground,
  fontFamily: SkillShareTextStyles.bodyFont,
  colorScheme: const ColorScheme.light(
    primary: SkillShareColors.lightPrimary,
    onPrimary: SkillShareColors.lightOnPrimary,
    primaryContainer: SkillShareColors.lightPrimaryContainer,
    secondary: SkillShareColors.lightSecondary,
    secondaryContainer: SkillShareColors.lightSecondaryContainer,
    error: SkillShareColors.lightError,
    onError: SkillShareColors.lightOnError,
    surface: SkillShareColors.lightSurface,
    onSurface: SkillShareColors.lightOnSurface,
    onSurfaceVariant: SkillShareColors.lightOnSurfaceVariant,
    outline: SkillShareColors.lightOutline,
    outlineVariant: SkillShareColors.lightOutlineVariant,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: SkillShareColors.lightSurface,
    foregroundColor: SkillShareColors.lightOnSurface,
    elevation: 0,
    centerTitle: false,
  ),
  textTheme: const TextTheme(
    headlineLarge: SkillShareTextStyles.headlineLg,
    headlineMedium: SkillShareTextStyles.headlineMd,
    titleLarge: SkillShareTextStyles.titleLg,
    titleMedium: SkillShareTextStyles.titleMd,
    bodyMedium: SkillShareTextStyles.bodyMd,
    bodySmall: SkillShareTextStyles.bodySm,
    labelLarge: SkillShareTextStyles.labelLg,
    labelMedium: SkillShareTextStyles.labelMd,
    labelSmall: SkillShareTextStyles.labelSm,
  ),
);

/// Resolved presentation attributes for a job status badge.
class JobStatusInfo {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;

  const JobStatusInfo({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
  });
}

/// Maps backend job status values into color-coded labels and styles.
JobStatusInfo resolveJobStatusInfo(String? rawStatus) {
  final normalized = (rawStatus ?? 'pending_admin').trim().toLowerCase();

  switch (normalized) {
    case 'open':
    case 'approved':
      return const JobStatusInfo(
        label: 'Open (Visible to Workers)',
        backgroundColor: successContainer,
        textColor: onSuccessContainer,
        icon: Icons.check_circle_outline,
      );
    case 'completed':
      return const JobStatusInfo(
        label: 'Completed',
        backgroundColor: successContainer,
        textColor: onSuccessContainer,
        icon: Icons.verified_outlined,
      );
    case 'rejected':
    case 'cancelled':
      return const JobStatusInfo(
        label: 'Rejected',
        backgroundColor: errorContainer,
        textColor: errorColor,
        icon: Icons.cancel_outlined,
      );
    case 'in_progress':
    case 'in progress':
      return const JobStatusInfo(
        label: 'In Progress',
        backgroundColor: Color(0xFFDBEAFE),
        textColor: Color(0xFF1E40AF),
        icon: Icons.engineering_outlined,
      );
    case 'pending_admin':
    case 'pending approval':
    case 'pending admin approval':
    case 'pending':
    case 'finding pros...':
    default:
      return const JobStatusInfo(
        label: 'Pending Admin Approval',
        backgroundColor: Color(0xFFFEF3C7),
        textColor: Color(0xFF92400E),
        icon: Icons.schedule,
      );
  }
}

/// Shared color-coded pill badge for job approval & lifecycle status.
class JobStatusBadge extends StatelessWidget {
  final String? status;
  final bool showIcon;
  final double fontSize;

  const JobStatusBadge({
    super.key,
    required this.status,
    this.showIcon = true,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final info = resolveJobStatusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: info.backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(info.icon, size: fontSize + 2, color: info.textColor),
            const SizedBox(width: 4),
          ],
          Text(
            info.label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: info.textColor,
            ),
          ),
        ],
      ),
    );
  }
}
