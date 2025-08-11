import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.inputFormatters,
    this.initialValue,
    this.focusNode,
    this.decoration,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final String? initialValue;
  final FocusNode? focusNode;
  final InputDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF212121),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          initialValue: initialValue,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          maxLines: maxLines,
          maxLength: maxLength,
          enabled: enabled,
          readOnly: readOnly,
          autofocus: autofocus,
          inputFormatters: inputFormatters,
          focusNode: focusNode,
          decoration: _buildDecoration(),
        ),
      ],
    );
  }

  InputDecoration _buildDecoration() {
    final baseDecoration = InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFF44336)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFFF44336), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
      errorStyle: const TextStyle(color: Color(0xFFF44336), fontSize: 12),
      filled: true,
      fillColor: enabled ? Colors.white : const Color(0xFFFAFAFA),
    );

    if (decoration != null) {
      return baseDecoration.copyWith(
        hintText: decoration!.hintText ?? baseDecoration.hintText,
        prefixIcon: decoration!.prefixIcon ?? baseDecoration.prefixIcon,
        suffixIcon: decoration!.suffixIcon ?? baseDecoration.suffixIcon,
        border: decoration!.border ?? baseDecoration.border,
        enabledBorder: decoration!.enabledBorder ?? baseDecoration.enabledBorder,
        focusedBorder: decoration!.focusedBorder ?? baseDecoration.focusedBorder,
        errorBorder: decoration!.errorBorder ?? baseDecoration.errorBorder,
        focusedErrorBorder: decoration!.focusedErrorBorder ?? baseDecoration.focusedErrorBorder,
        contentPadding: decoration!.contentPadding ?? baseDecoration.contentPadding,
        hintStyle: decoration!.hintStyle ?? baseDecoration.hintStyle,
        errorStyle: decoration!.errorStyle ?? baseDecoration.errorStyle,
        filled: decoration!.filled ?? baseDecoration.filled,
        fillColor: decoration!.fillColor ?? baseDecoration.fillColor,
      );
    }

    return baseDecoration;
  }
}
