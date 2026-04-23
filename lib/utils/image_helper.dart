import 'package:flutter/material.dart';
import 'constants.dart';

// Helper function to determine if URL is an asset or network image
Widget buildImage(String imageUrl, {
  BoxFit fit = BoxFit.cover,
  double? width,
  double? height,
  Widget? errorWidget,
}) {
  if (imageUrl.startsWith('assets/') || imageUrl.startsWith('images/')) {
    // Asset image
    return Image.asset(
      imageUrl,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => errorWidget ?? Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryGreen.withOpacity(0.1),
              AppColors.primaryOrange.withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          Icons.restaurant,
          color: AppColors.primaryGreen,
          size: 32,
        ),
      ),
    );
  } else {
    // Network image
    return Image.network(
      imageUrl,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) => errorWidget ?? Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryGreen.withOpacity(0.1),
              AppColors.primaryOrange.withOpacity(0.1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(
          Icons.restaurant,
          color: AppColors.primaryGreen,
          size: 32,
        ),
      ),
    );
  }
}