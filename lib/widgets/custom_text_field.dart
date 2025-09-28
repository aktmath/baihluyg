import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/constants.dart';

class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hintText;
  final String? errorText;
  final TextEditingController? controller;
  final Function(String)? onChanged;
  final Function()? onTap;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool readOnly;
  final int? maxLines;
  final int? maxLength;
  final bool enabled;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final String? suffixText;
  final TextStyle? style;
  final double borderRadius;
  final Color? fillColor;
  final bool isRequired;

  const CustomTextField({
    Key? key,
    this.label,
    this.hintText,
    this.errorText,
    this.controller,
    this.onChanged,
    this.onTap,
    this.validator,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.prefixIcon,
    this.suffixIcon,
    this.readOnly = false,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.suffixText,
    this.style,
    this.borderRadius = 12,
    this.fillColor,
    this.isRequired = false,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Row(
            children: [
              Text(
                widget.label!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              if (widget.isRequired)
                Text(
                  ' *',
                  style: TextStyle(
                    color: Colors.red.shade500,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          validator: widget.validator,
          obscureText: _obscureText,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          readOnly: widget.readOnly,
          enabled: widget.enabled,
          maxLines: widget.maxLines,
          maxLength: widget.maxLength,
          textCapitalization: widget.textCapitalization,
          style: widget.style ??
              TextStyle(
                fontSize: 16,
                color: widget.enabled
                    ? AppColors.textPrimary
                    : Colors.grey.shade500,
              ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 16,
            ),
            filled: true,
            fillColor: widget.fillColor ??
                (widget.enabled ? Colors.grey.shade50 : Colors.grey.shade100),
            prefixIcon: widget.prefixIcon,
            suffixIcon: _buildSuffixIcon(),
            suffixText: widget.suffixText,
            suffixStyle: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: AppColors.primary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: Colors.red.shade400,
                width: 1,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: Colors.red.shade400,
                width: 2,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
                width: 1,
              ),
            ),
            contentPadding: const EdgeInsets.all(16),
            counterText: '',
            errorText: widget.errorText,
            errorStyle: TextStyle(
              color: Colors.red.shade600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget? _buildSuffixIcon() {
    if (widget.obscureText) {
      return IconButton(
        icon: Icon(
          _obscureText ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey.shade600,
          size: 20,
        ),
        onPressed: () {
          setState(() {
            _obscureText = !_obscureText;
          });
        },
      );
    }
    return widget.suffixIcon;
  }
}

// Önceden tanımlı text field tarzları
class AppTextField {
  static Widget email({
    String? label = 'Email',
    String? hintText = 'Email adresinizi girin',
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    bool isRequired = true,
  }) {
    return CustomTextField(
      label: label,
      hintText: hintText,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      keyboardType: TextInputType.emailAddress,
      textCapitalization: TextCapitalization.none,
      prefixIcon: Icon(Icons.email_outlined, color: Colors.grey.shade600),
      isRequired: isRequired,
    );
  }

  static Widget password({
    String? label = 'Şifre',
    String? hintText = 'Şifrenizi girin',
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    bool isRequired = true,
  }) {
    return CustomTextField(
      label: label,
      hintText: hintText,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      obscureText: true,
      prefixIcon: Icon(Icons.lock_outline, color: Colors.grey.shade600),
      isRequired: isRequired,
    );
  }

  static Widget number({
    String? label,
    String? hintText,
    String? hint, // Backward compatibility için eklendi
    String? suffixText,
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    bool isRequired = false,
    double? min,
    double? max,
  }) {
    return CustomTextField(
      label: label,
      hintText: hintText ?? hint, // hint parametresini hintText'e yönlendir
      suffixText: suffixText,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
      ],
      isRequired: isRequired,
    );
  }

  static Widget weight({
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    bool isRequired = false,
  }) {
    return AppTextField.number(
      label: 'Kilo',
      hintText: 'Kilonuzu girin',
      suffixText: 'kg',
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      isRequired: isRequired,
    );
  }

  static Widget height({
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    bool isRequired = false,
  }) {
    return AppTextField.number(
      label: 'Boy',
      hintText: 'Boyunuzu girin',
      suffixText: 'cm',
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      isRequired: isRequired,
    );
  }

  static Widget age({
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    bool isRequired = false,
  }) {
    return CustomTextField(
      label: 'Yaş',
      hintText: 'Yaşınızı girin',
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      isRequired: isRequired,
    );
  }

  static Widget search({
    String? hintText = 'Ara...',
    TextEditingController? controller,
    Function(String)? onChanged,
    VoidCallback? onClear,
  }) {
    return CustomTextField(
      hintText: hintText,
      controller: controller,
      onChanged: onChanged,
      prefixIcon: Icon(Icons.search, color: Colors.grey.shade600),
      suffixIcon: controller?.text.isNotEmpty == true
          ? IconButton(
              icon: Icon(Icons.clear, color: Colors.grey.shade600),
              onPressed: onClear,
            )
          : null,
      borderRadius: 25,
      fillColor: Colors.grey.shade100,
    );
  }

  static Widget multiline({
    String? label,
    String? hintText,
    TextEditingController? controller,
    Function(String)? onChanged,
    String? Function(String?)? validator,
    int maxLines = 3,
    int? maxLength,
    bool isRequired = false,
  }) {
    return CustomTextField(
      label: label,
      hintText: hintText,
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLength,
      isRequired: isRequired,
      textCapitalization: TextCapitalization.sentences,
    );
  }
}
