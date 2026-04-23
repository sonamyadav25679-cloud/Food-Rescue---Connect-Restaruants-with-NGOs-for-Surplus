import 'package:flutter/material.dart';
import '../../models/donation.dart';
import '../../utils/constants.dart';
import '../../utils/image_helper.dart';
import '../../widgets/custom_button.dart';

class DonationCard extends StatefulWidget {
  final Donation donation;
  final VoidCallback? onTap;
  final bool showActions;
  final VoidCallback? onRequest;
  final VoidCallback? onUpdateStatus;

  const DonationCard({
    super.key,
    required this.donation,
    this.onTap,
    this.showActions = false,
    this.onRequest,
    this.onUpdateStatus,
  });

  @override
  State<DonationCard> createState() => _DonationCardState();
}

class _DonationCardState extends State<DonationCard> with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: AppConstants.animationNormal,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _fadeController = AnimationController(
      duration: AppConstants.animationFast,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // Start entrance animation
    _scaleController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _fadeAnimation]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: AppGradients.card,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          boxShadow: [
            AppShadows.soft,
            if (isDark) AppShadows.neumorphism,
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppConstants.borderRadius),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppConstants.borderRadius),
            splashColor: AppColors.primaryGreen.withOpacity(0.1),
            highlightColor: AppColors.primaryGreen.withOpacity(0.05),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image and Title Row
                  Row(
                    children: [
                      Hero(
                        tag: 'donation_image_${widget.donation.id}',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [AppShadows.soft],
                            ),
                            child: buildImage(
                              widget.donation.imageUrl,
                              fit: BoxFit.cover,
                              width: 80,
                              height: 80,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Hero(
                              tag: 'donation_title_${widget.donation.id}',
                              child: Material(
                                color: Colors.transparent,
                                child: Text(
                                  widget.donation.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.donation.donorName,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? AppColors.darkOnSurfaceSecondary
                                    : AppColors.onSurfaceSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor().withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: _getStatusColor().withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                widget.donation.status.name.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _getStatusColor(),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Description
                  Text(
                    widget.donation.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark
                          ? AppColors.darkOnSurfaceSecondary
                          : AppColors.onSurfaceSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 16),

                  // Details Row
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkSurface.withOpacity(0.5)
                          : AppColors.surface.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildDetailItem(
                          _getCategoryIcon(widget.donation.category),
                          widget.donation.foodType,
                        ),
                        const SizedBox(width: 16),
                        _buildDetailItem(
                          Icons.access_time,
                          widget.donation.pickupTime,
                        ),
                        const SizedBox(width: 16),
                        _buildDetailItem(
                          Icons.inventory,
                          '${widget.donation.quantity}',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Category-specific info
                  _buildCategoryInfo(widget.donation),

                  const SizedBox(height: 12),

                  // Address with location tap
                  InkWell(
                    onTap: () {
                      if (widget.donation.latitude != null && widget.donation.longitude != null) {
                        Navigator.of(context).pushNamed('/live-map', arguments: {
                          'donation': widget.donation,
                          'focusLocation': true,
                        });
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Location not available for this donation')),
                        );
                      }
                    },
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.location_on,
                            size: 16,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.donation.address,
                            style: TextStyle(
                              fontSize: 14,
                              color: widget.donation.latitude != null && widget.donation.longitude != null
                                  ? AppColors.primaryGreen
                                  : (isDark
                                      ? AppColors.darkOnSurfaceSecondary
                                      : AppColors.onSurfaceSecondary),
                              decoration: widget.donation.latitude != null && widget.donation.longitude != null
                                  ? TextDecoration.underline
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (widget.donation.latitude != null && widget.donation.longitude != null)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.map,
                              size: 14,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Actions
                  if (widget.showActions) ...[
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        if (widget.donation.status == DonationStatus.available && widget.onRequest != null)
                          Expanded(
                            child: CustomButton(
                              text: 'Request Donation',
                              onPressed: widget.onRequest,
                              isSmall: true,
                              icon: Icons.handshake,
                            ),
                          ),
                        if (widget.donation.status == DonationStatus.pending && widget.onUpdateStatus != null)
                          Expanded(
                            child: CustomButton(
                              text: 'Update Status',
                              onPressed: widget.onUpdateStatus,
                              isSmall: true,
                              icon: Icons.update,
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.primaryGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 14,
            color: AppColors.primaryGreen,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  IconData _getCategoryIcon(DonationCategory category) {
    switch (category) {
      case DonationCategory.food:
        return Icons.restaurant;
      case DonationCategory.clothes:
        return Icons.checkroom;
      case DonationCategory.otherMaterials:
        return Icons.inventory_2;
    }
  }

  Widget _buildCategoryInfo(Donation donation) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String infoText = '';
    IconData infoIcon = Icons.info_outline;
    
    switch (donation.category) {
      case DonationCategory.clothes:
        if (donation.clothesDetails != null) {
          final details = donation.clothesDetails!;
          List<String> info = [];
          if (details.size != null) info.add(details.size!);
          if (details.gender != null) info.add(details.gender!);
          if (info.isNotEmpty) infoText = info.join(' | ');
        }
        break;
      case DonationCategory.otherMaterials:
        if (donation.otherMaterialDetails != null) {
          final details = donation.otherMaterialDetails!;
          if (details.materialType != null) {
            infoText = details.materialType!;
            infoIcon = Icons.category;
          }
        }
        break;
      case DonationCategory.food:
        infoText = donation.foodType;
        infoIcon = Icons.restaurant;
        break;
    }

    if (infoText.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primaryPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(infoIcon, size: 16, color: AppColors.primaryPurple),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              infoText,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? AppColors.darkOnSurface : AppColors.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (widget.donation.status) {
      case DonationStatus.available:
        return AppColors.statusAvailable;
      case DonationStatus.pending:
        return AppColors.statusPending;
      case DonationStatus.collected:
        return AppColors.statusCollected;
      case DonationStatus.completed:
        return AppColors.statusCompleted;
      default:
        return AppColors.onSurface;
    }
  }
}
