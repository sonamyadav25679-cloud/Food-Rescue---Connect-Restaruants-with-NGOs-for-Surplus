import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final double? width;
  final double? height;
  final IconData? icon;
  final bool isSmall;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.width,
    this.height,
    this.icon,
    this.isSmall = false,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: AppConstants.animationFast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    _bounceController = AnimationController(
      duration: AppConstants.animationNormal,
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (!widget.isLoading && widget.onPressed != null) {
      _scaleController.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (!widget.isLoading && widget.onPressed != null) {
      _scaleController.reverse();
    }
  }

  void _onTapCancel() {
    _scaleController.reverse();
  }

  void _handleTap() {
    if (!widget.isLoading && widget.onPressed != null) {
      _bounceController.forward().then((_) {
        _bounceController.reverse();
      });
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final buttonStyle = widget.isOutlined
        ? OutlinedButton.styleFrom(
            side: BorderSide(
              color: isDark ? AppColors.primaryGreen : AppColors.primaryGreen,
              width: 2,
            ),
            foregroundColor: AppColors.primaryGreen,
            backgroundColor: Colors.transparent,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isSmall ? 16 : 24,
              vertical: widget.isSmall ? 10 : 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            elevation: 0,
            shadowColor: Colors.transparent,
          )
        : ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: AppColors.onPrimary,
            elevation: 0,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isSmall ? 16 : 24,
              vertical: widget.isSmall ? 10 : 14,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            ),
            shadowColor: Colors.transparent,
          );

    final child = widget.isLoading
        ? SizedBox(
            height: widget.isSmall ? 16 : 20,
            width: widget.isSmall ? 16 : 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.isOutlined ? AppColors.primaryGreen : AppColors.onPrimary,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: widget.isSmall ? 16 : 20,
                  color: widget.isOutlined ? AppColors.primaryGreen : AppColors.onPrimary,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                widget.text,
                style: TextStyle(
                  fontSize: widget.isSmall ? 14 : 16,
                  fontWeight: FontWeight.w600,
                  color: widget.isOutlined ? AppColors.primaryGreen : AppColors.onPrimary,
                ),
              ),
            ],
          );

    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _bounceAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value * _bounceAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: _handleTap,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: widget.isOutlined
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                )
              : BoxDecoration(
                  gradient: AppGradients.button,
                  borderRadius: BorderRadius.circular(AppConstants.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
          child: widget.isOutlined
              ? OutlinedButton(
                  onPressed: widget.isLoading ? null : _handleTap,
                  style: buttonStyle,
                  child: child,
                )
              : ElevatedButton(
                  onPressed: widget.isLoading ? null : _handleTap,
                  style: buttonStyle,
                  child: child,
                ),
        ),
      ),
    );
  }
}
