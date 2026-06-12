import 'package:flutter/material.dart';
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
    final colors = Theme.of(context).colorScheme;
    final spinnerColor = variant == ScButtonVariant.danger
        ? colors.onError
        : colors.onPrimary;

    final child = isLoading
        ? SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: spinnerColor,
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
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            textStyle: AppTextStyles.button,
          ),
          child: child,
        ),
      ScButtonVariant.secondary => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            elevation: 0,
            textStyle: AppTextStyles.button.copyWith(color: colors.onPrimaryContainer),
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
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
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
