import 'package:flutter/material.dart';
import 'package:smartcart/core/theme/app_colors.dart';
import 'package:smartcart/core/theme/app_text_styles.dart';

enum ScButtonVariant { primary, secondary, outline, danger }

class ScButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ScButtonVariant variant;
  final bool isLoading;
  final bool isExpanded;
  final IconData? icon;

  const ScButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = ScButtonVariant.primary,
    this.isLoading = false,
    this.isExpanded = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final child = isLoading
        ? const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final button = switch (variant) {
      ScButtonVariant.primary => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            textStyle: AppTextStyles.button,
          ),
          child: child,
        ),
      ScButtonVariant.secondary => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            foregroundColor: AppColors.primary,
            elevation: 0,
            textStyle: AppTextStyles.button.copyWith(color: AppColors.primary),
          ),
          child: child,
        ),
      ScButtonVariant.outline => OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          child: child,
        ),
      ScButtonVariant.danger => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            textStyle: AppTextStyles.button,
          ),
          child: child,
        ),
    };

    if (isExpanded) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
