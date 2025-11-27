import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../style/colours.dart';
import '../../style/text.dart';
import '../../utils/core_utils.dart';

class InputField extends StatelessWidget {
  const InputField({
    super.key,
    this.validator,
    required this.controller,
    this.obscureText = false,
    this.defaultValidation = true,
    this.enabled = true,
    this.readOnly = false,
    this.expandable = false,
    this.suffixIcon,
    this.prefix,
    this.prefixIcon,
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.profile,
    this.contextPadding,
    this.focusNode,
    this.onTap,
  });

  final Widget? suffixIcon;
  final Widget? prefix; // ✅ Added
  final Widget? prefixIcon; // ✅ Added
  final String? hintText;
  final String? Function(String? value)? validator;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool defaultValidation;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? profile;
  final bool enabled;
  final bool readOnly;
  final EdgeInsetsGeometry? contextPadding;
  final FocusNode? focusNode;
  final VoidCallback? onTap;
  final bool expandable;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      focusNode: focusNode,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      maxLines: expandable ? 5 : 1,
      minLines: expandable ? 1 : null,
      style: AppTextStyles.body(context),
      onTap: onTap,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: context.theme.primaryColor),
        ),
        hintText: hintText,
        suffixIcon: suffixIcon,
        hintStyle: AppTextStyles.subtitle(context),
        suffixIconColor: Colours.accentGreen,
        prefix: prefix,
        prefixIcon: prefixIcon,
        contentPadding:
            contextPadding ?? const EdgeInsets.symmetric(horizontal: 16),
        filled: true,
        fillColor: CoreUtils.adaptiveColour(
          context,
          lightModeColour: Colours.textPrimaryLight,
          darkModeColour: Colours.backgroundDark,
        ),
      ),
      inputFormatters: inputFormatters,
      validator:
          defaultValidation
              ? (value) {
                if (value == null || value.isEmpty) return 'Required Field';
                return validator?.call(value);
              }
              : validator,
    );
  }
}
