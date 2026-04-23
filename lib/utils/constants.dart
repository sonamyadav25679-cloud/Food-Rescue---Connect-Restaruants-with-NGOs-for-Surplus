import 'package:flutter/material.dart';
import '../models/user.dart';

class AppColors {
  // Attractive Mixed Gradient Theme Colors
  static const Color primaryPurple = Color(0xFF8B5CF6); // Vibrant purple
  static const Color primaryBlue = Color(0xFF06B6D4);   // Bright cyan
  static const Color secondaryPink = Color(0xFFEC4899);  // Hot pink
  static const Color secondaryOrange = Color(0xFFF97316); // Bright orange
  static const Color accentGreen = Color(0xFF10B981);    // Emerald green
  static const Color accentYellow = Color(0xFFF59E0B);   // Amber yellow
  static const Color accentRed = Color(0xFFEF4444);      // Bright red
  static const Color accentIndigo = Color(0xFF6366F1);   // Bright indigo

  // Legacy color names (for backward compatibility)
  static const Color primaryGreen = primaryPurple;
  static const Color primaryOrange = primaryBlue;

  // Light Theme Colors
  static const Color background = Colors.white;
  static const Color surface = Color(0xFFF8F9FA);
  static const Color onPrimary = Colors.white;
  static const Color onSurface = Color(0xFF1A1A1A);
  static const Color onSurfaceSecondary = Color(0xFF6B7280);
  static const Color cardBackground = Colors.white;
  static const Color divider = Color(0xFFE5E7EB);

  // Status Colors
  static const Color statusAvailable = Color(0xFF10B981); // Green
  static const Color statusPending = Color(0xFFF59E0B);   // Amber
  static const Color statusAccepted = Color(0xFF3B82F6);  // Blue
  static const Color statusCollected = Color(0xFF6B7280); // Gray
  static const Color statusCompleted = Color(0xFF8B5CF6); // Purple

  // Dark Theme Colors
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkOnSurface = Color(0xFFF1F5F9);
  static const Color darkOnSurfaceSecondary = Color(0xFF94A3B8);
  static const Color darkCardBackground = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF475569);
}

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primaryPurple, AppColors.primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondary = LinearGradient(
    colors: [AppColors.secondaryPink, AppColors.secondaryOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accent = LinearGradient(
    colors: [AppColors.accentGreen, AppColors.accentYellow],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient button = LinearGradient(
    colors: [AppColors.primaryPurple, AppColors.primaryBlue],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient card = LinearGradient(
    colors: [Colors.white, Color(0xFFF8F9FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient header = LinearGradient(
    colors: [AppColors.primaryPurple, AppColors.primaryBlue],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient fab = LinearGradient(
    colors: [AppColors.primaryPurple, AppColors.primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient login = LinearGradient(
    colors: [AppColors.primaryPurple, AppColors.primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppShadows {
  static const BoxShadow soft = BoxShadow(
    color: Color(0x1A000000),
    blurRadius: 8,
    offset: Offset(0, 2),
  );

  static const BoxShadow medium = BoxShadow(
    color: Color(0x1F000000),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  static const BoxShadow strong = BoxShadow(
    color: Color(0x29000000),
    blurRadius: 16,
    offset: Offset(0, 6),
  );

  static const BoxShadow neumorphism = BoxShadow(
    color: Color(0x0D000000),
    blurRadius: 20,
    offset: Offset(0, 8),
    spreadRadius: -4,
  );
}

class AppConstants {
  static const double borderRadius = 16.0;
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusLarge = 24.0;
  static const double elevation = 4.0;
  static const double elevationHigh = 8.0;

  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
}

// Donation Categories for RescueNet Enhancement
enum DonationCategory {
  food('Food', '🍎'),
  clothes('Clothes', '👕'),
  otherMaterials('Other Materials', '📦');

  final String displayName;
  final String emoji;

  const DonationCategory(this.displayName, this.emoji);

  String get icon => emoji;
}

// Role-based access control for donations
class DonorPermissions {
  // Map of user roles to allowed donation categories
  static Map<UserRole, List<DonationCategory>> get allowedCategories => {
    UserRole.restaurant: [DonationCategory.food],
    UserRole.individual: DonationCategory.values.toList(),
    UserRole.ngo: DonationCategory.values.toList(),
    UserRole.admin: DonationCategory.values.toList(),
  };

  static List<DonationCategory> getCategoriesForRole(UserRole role) {
    return allowedCategories[role] ?? [DonationCategory.food];
  }

  static bool canDonateCategory(UserRole role, DonationCategory category) {
    return allowedCategories[role]?.contains(category) ?? false;
  }
}
