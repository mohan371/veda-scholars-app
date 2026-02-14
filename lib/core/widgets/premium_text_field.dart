import 'package:flutter/material.dart';
import '../design_system/design_system.dart';

/// Premium TextField - Production-grade input with perfect alignment
/// 
/// Features:
/// - Perfect vertical centering
/// - Gold focus border
/// - No label jump animation
/// - Consistent padding
/// - Premium styling
class PremiumTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final int? maxLines;
  final bool enabled;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool autofocus;

  const PremiumTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.enabled = true,
    this.focusNode,
    this.textInputAction,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      maxLines: obscureText ? 1 : maxLines,
      enabled: enabled,
      focusNode: focusNode,
      textInputAction: textInputAction,
      autofocus: autofocus,
      textAlignVertical: TextAlignVertical.center,
      style: AppTypography.bodyLarge.copyWith(
        color: AppColors.textPrimary,
        height: 1.5,
      ),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                color: AppColors.premiumGold,
                size: 20,
              )
            : null,
        suffixIcon: suffixIcon,
        
        // Label styling - no jump
        labelStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
          height: 1.0,
        ),
        floatingLabelStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.premiumGold,
          height: 1.0,
        ),
        
        // Hint styling
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: AppColors.textTertiary,
          height: 1.5,
        ),
        
        // Perfect vertical centering
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        
        // Filled background
        filled: true,
        fillColor: AppColors.surfaceLight,
        
        // Border styling
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: BorderSide(
            color: AppColors.borderLight,
            width: 1.5,
          ),
        ),
        
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: BorderSide(
            color: AppColors.borderLight,
            width: 1.5,
          ),
        ),
        
        // Gold focus border
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: const BorderSide(
            color: AppColors.premiumGold,
            width: 2.0,
          ),
        ),
        
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
        
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 2.0,
          ),
        ),
        
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: BorderSide(
            color: AppColors.borderLight.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        
        // Error styling
        errorStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.error,
          height: 1.2,
        ),
        
        // Consistent alignment
        alignLabelWithHint: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
    );
  }
}

/// Premium TextField for dark backgrounds (glassmorphism style)
class PremiumTextFieldDark extends StatelessWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final int? maxLines;

  const PremiumTextFieldDark({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: obscureText ? 1 : maxLines,
      textAlignVertical: TextAlignVertical.center,
      style: AppTypography.bodyLarge.copyWith(
        color: Colors.white,
        height: 1.5,
      ),
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: AppColors.premiumGold, size: 20)
            : null,
        suffixIcon: suffixIcon,
        
        labelStyle: AppTypography.bodyMedium.copyWith(
          color: Colors.white.withOpacity(0.7),
        ),
        floatingLabelStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.premiumGold,
        ),
        hintStyle: AppTypography.bodyMedium.copyWith(
          color: Colors.white.withOpacity(0.5),
        ),
        
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: const BorderSide(
            color: AppColors.premiumGold,
            width: 2.0,
          ),
        ),
        
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 1.5,
          ),
        ),
        
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 2.0,
          ),
        ),
        
        errorStyle: AppTypography.bodySmall.copyWith(
          color: AppColors.error,
        ),
        
        alignLabelWithHint: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
    );
  }
}
