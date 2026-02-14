import 'package:flutter/material.dart';
import '../../core/design_system/design_system.dart';

/// Premium University Card - Matching website style
class PremiumUniversityCard extends StatefulWidget {
  final String name;
  final String location;
  final String? ranking;
  final String? logoUrl;
  final String? fee;
  final String? nextIntake;
  final VoidCallback? onTap;

  const PremiumUniversityCard({
    super.key,
    required this.name,
    required this.location,
    this.ranking,
    this.logoUrl,
    this.fee,
    this.nextIntake,
    this.onTap,
  });

  @override
  State<PremiumUniversityCard> createState() => _PremiumUniversityCardState();
}

class _PremiumUniversityCardState extends State<PremiumUniversityCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _isHovered = true);
          _controller.forward();
        },
        onExit: (_) {
          setState(() => _isHovered = false);
          _controller.reverse();
        },
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: _isHovered
                      ? AppColors.premiumGold.withOpacity(0.15)
                      : Colors.black.withOpacity(0.06),
                  blurRadius: _isHovered ? 20 : 10,
                  offset: Offset(0, _isHovered ? 8 : 4),
                ),
              ],
            ),
            child: Padding(
              padding: AppSpacing.paddingLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo and Ranking Row
                  Row(
                    children: [
                      // University Logo
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: Border.all(
                            color: AppColors.borderLight,
                            width: 1,
                          ),
                        ),
                        child: widget.logoUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                child: Image.network(
                                  widget.logoUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.school,
                                    color: AppColors.primaryNavy,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.school,
                                color: AppColors.primaryNavy,
                                size: 30,
                              ),
                      ),
                      
                      const Spacer(),
                      
                      // Ranking Badge
                      if (widget.ranking != null)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGradients.goldButton,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                          ),
                          child: Text(
                            widget.ranking!,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textOnGold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.md),

                  // University Name
                  Text(
                    widget.name,
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  SizedBox(height: AppSpacing.xs),

                  // Location
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          widget.location,
                          style: AppTypography.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: AppSpacing.md),

                  // Divider
                  Container(
                    height: 1,
                    color: AppColors.borderLight,
                  ),

                  SizedBox(height: AppSpacing.md),

                  // Fee and Intake Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Fee
                      if (widget.fee != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tuition Fee',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xs),
                            Text(
                              widget.fee!,
                              style: AppTypography.titleSmall.copyWith(
                                color: AppColors.premiumGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),

                      // Next Intake
                      if (widget.nextIntake != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Next Intake',
                              style: AppTypography.labelSmall.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xs),
                            Text(
                              widget.nextIntake!,
                              style: AppTypography.bodyMedium.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
