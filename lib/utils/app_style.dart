import 'package:flutter/material.dart';

/// Centralized app styling and theme colors
/// Following Best_jobs repository structure
class AppColors {
  // Primary gradient colors
  static const Color primaryPurple = Color(0xFF8B5CF6);
  static const Color deepPurple = Color(0xFF6D3FAD);
  static const Color secondaryPurple = Color(0xFF6366F1);
  
  // Background colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color backgroundGray = Color(0xFFF8FAFC);
  
  // Text colors
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textTertiary = Color(0xFF94A3B8);
  
  // Border colors
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color borderMedium = Color(0xFFCBD5E1);
  
  // Status colors
  static const Color statusActive = Color(0xFF4CAF50); // Green
  static const Color statusPending = Color(0xFFFF9800); // Orange
  static const Color statusExpired = Color(0xFFF44336); // Red
  static const Color statusArchived = Color(0xFF9E9E9E); // Gray
  
  // Partner type colors
  static const Color typeEducation = Color(0xFF2196F3); // Blue
  static const Color typeEnterprise = Color(0xFFF44336); // Red
  static const Color typeOrganization = Color(0xFF4CAF50); // Green
  static const Color typeGovernment = Color(0xFF9575CD); // Light Purple
  
  // Semantic colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
}

/// Text styles used throughout the app
class AppTextStyles {
  // Headings
  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  // Body text
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );
  
  // Special text styles
  static const TextStyle labelBold = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );
  
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );
  
  // White text variants (for gradient backgrounds)
  static const TextStyle whiteHeading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );
  
  static const TextStyle whiteBody = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );
}

/// Common gradient used throughout the app
class AppGradients {
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.deepPurple,
      AppColors.white,
    ],
  );
}

/// Common spacing values
class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
}

/// Common border radius values
class AppRadius {
  static const double small = 8.0;
  static const double medium = 12.0;
  static const double large = 16.0;
  static const double circle = 999.0;
}
