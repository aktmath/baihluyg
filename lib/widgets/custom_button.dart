import 'package:flutter/material.dart';
import '../utils/constants.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool isLoading;
  final IconData? icon;
  final bool isOutlined;
  final bool isDisabled;
  final double fontSize;
  final FontWeight fontWeight;

  const CustomButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.height = 50,
    this.borderRadius = 12,
    this.isLoading = false,
    this.icon,
    this.isOutlined = false,
    this.isDisabled = false,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: isOutlined
          ? _buildOutlinedButton(context)
          : _buildElevatedButton(context),
    );
  }

  Widget _buildElevatedButton(BuildContext context) {
    return ElevatedButton(
      onPressed: (isDisabled || isLoading) ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.primary,
        foregroundColor: textColor ?? Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        elevation: isDisabled ? 0 : 2,
        shadowColor: AppColors.primary.withOpacity(0.3),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlinedButton(BuildContext context) {
    return OutlinedButton(
      onPressed: (isDisabled || isLoading) ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: backgroundColor ?? AppColors.primary,
        side: BorderSide(
          color: isDisabled
              ? Colors.grey.shade300
              : backgroundColor ?? AppColors.primary,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildButtonContent() {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            textColor ?? (isOutlined ? AppColors.primary : Colors.white),
          ),
        ),
      );
    }

    List<Widget> children = [];

    if (icon != null) {
      children.add(Icon(icon, size: 20));
      children.add(const SizedBox(width: 8));
    }

    children.add(
      Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: isDisabled ? Colors.grey.shade400 : null,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: children,
    );
  }
}

// Önceden tanımlı buton tarzları
class AppButton {
  static Widget primary({
    required String text,
    required VoidCallback? onPressed,
    double? width,
    bool isLoading = false,
    IconData? icon,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      width: width,
      isLoading: isLoading,
      icon: icon,
      backgroundColor: AppColors.primary,
    );
  }

  static Widget secondary({
    required String text,
    required VoidCallback? onPressed,
    double? width,
    bool isLoading = false,
    IconData? icon,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      width: width,
      isLoading: isLoading,
      icon: icon,
      backgroundColor: AppColors.secondary,
    );
  }

  static Widget outline({
    required String text,
    required VoidCallback? onPressed,
    double? width,
    bool isLoading = false,
    IconData? icon,
    Color? borderColor,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      width: width,
      isLoading: isLoading,
      icon: icon,
      isOutlined: true,
      backgroundColor: borderColor,
    );
  }

  static Widget danger({
    required String text,
    required VoidCallback? onPressed,
    double? width,
    bool isLoading = false,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      width: width,
      isLoading: isLoading,
      backgroundColor: Colors.red.shade500,
    );
  }

  static Widget success({
    required String text,
    required VoidCallback? onPressed,
    double? width,
    bool isLoading = false,
    IconData? icon,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      width: width,
      isLoading: isLoading,
      icon: icon,
      backgroundColor: Colors.green.shade500,
    );
  }

  static Widget small({
    required String text,
    required VoidCallback? onPressed,
    double? width,
    bool isLoading = false,
    IconData? icon,
  }) {
    return CustomButton(
      text: text,
      onPressed: onPressed,
      width: width,
      height: 36,
      isLoading: isLoading,
      icon: icon,
      fontSize: 14,
      borderRadius: 8,
    );
  }
}
