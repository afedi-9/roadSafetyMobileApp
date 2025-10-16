import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final bool isLoading;
  final Color? color;
  final Color? textColor;
  final double? width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Widget? icon;
  final bool isOutlined;
  final bool isDisabled;
  final double? elevation;
  final Color? disabledColor;
  final Color? disabledTextColor;

  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.label,
    this.isLoading = false,
    this.color,
    this.textColor,
    this.width,
    this.height = 50.0,
    this.borderRadius = 12.0,
    this.padding,
    this.icon,
    this.isOutlined = false,
    this.isDisabled = false,
    this.elevation,
    this.disabledColor,
    this.disabledTextColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final buttonColor = color ?? theme.primaryColor;
    final buttonTextColor = textColor ?? Colors.white;
    final disabledButtonColor = disabledColor ?? buttonColor.withOpacity(0.5);
    final disabledButtonTextColor = disabledTextColor ?? buttonTextColor.withOpacity(0.5);

    return SizedBox(
      width: width,
      height: height,
      child: isOutlined
          ? OutlinedButton(
              onPressed: isDisabled || isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: isDisabled ? disabledButtonTextColor : buttonColor,
                side: BorderSide(
                  color: isDisabled ? disabledButtonColor : buttonColor,
                  width: 1.5,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                padding: padding,
                elevation: elevation,
              ),
              child: _buildChild(theme, buttonTextColor, disabledButtonTextColor),
            )
          : ElevatedButton(
              onPressed: isDisabled || isLoading ? null : onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: isDisabled ? disabledButtonColor : buttonColor,
                foregroundColor: isDisabled ? disabledButtonTextColor : buttonTextColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                padding: padding,
                elevation: elevation,
              ),
              child: _buildChild(theme, buttonTextColor, disabledButtonTextColor),
            ),
    );
  }

  Widget _buildChild(ThemeData theme, Color textColor, Color disabledTextColor) {
    if (isLoading) {
      return SizedBox(
        height: 24,
        width: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            isOutlined ? theme.primaryColor : Colors.white,
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          icon!,
          const SizedBox(width: 8),
        ],
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: isDisabled ? disabledTextColor : textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
