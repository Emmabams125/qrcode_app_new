import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../style/text.dart';
import 'input_field.dart';

class VerticalLabelField extends StatelessWidget {
  const VerticalLabelField({
    super.key,
    required this.label,
    this.suffixIcon,
    this.prefix,
    this.prefixIcon,
    this.hintText,
    this.validator,
    required this.controller,
    this.keyboardType,
    this.obscureText = false,
    this.defaultValidation = true,
    this.inputFormatters,
    this.profile,
    this.enabled = true,
    this.readOnly = false,
    this.contextPadding,
    this.focusNode,
    this.mainFieldFlex = 1,
    this.prefixFlex = 1,
    this.decoration,
    required TextStyle style,
  });

  final String label;
  final Widget? suffixIcon;
  final Widget? prefix;
  final Widget? prefixIcon;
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
  final int mainFieldFlex;
  final int prefixFlex;
  final InputDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.bricolageGrotesque(
            fontWeight: FontWeight.w500,
            fontSize: 20.sp,
            color: const Color(0xFF11183C),
            height: 1.2,
          ),
        ),
        const Gap(10),
        Row(
          children: [
            if (prefix != null) ...[
              Expanded(child: prefix!, flex: prefixFlex),
              const Gap(10),
            ],
            Expanded(
              flex: mainFieldFlex,
              child: TextField(
                controller: controller,
                style: GoogleFonts.bricolageGrotesque(
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF11183C),
                ),
                focusNode: focusNode,
                keyboardType: keyboardType,
                obscureText: obscureText,
                inputFormatters: inputFormatters,
                enabled: enabled,
                readOnly: readOnly,
                decoration: (decoration ?? const InputDecoration()).copyWith(
                  hintText: hintText,
                  suffixIcon: suffixIcon,
                  contentPadding:
                      contextPadding ??
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
