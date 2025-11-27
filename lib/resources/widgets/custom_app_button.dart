import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:qrcode_app/style/colours.dart';
import 'package:qrcode_app/style/text.dart';

import '../miniwidgets/dimensions.dart';
import '../miniwidgets/helpers.dart';

class CustomAppButton extends StatelessWidget {
  final void Function()? onTap;
  final String? text;
  final Widget? icon; // ✅ New
  final TextStyle? style;
  final double? buttonWidth;
  final double? buttonHeight;
  final double? maxWidth;
  final double? maxHeight;
  final Color? bgColor;
  final BorderRadius? borderRadius;
  final bool? isLoading;
  final EdgeInsetsGeometry? padding;
  final BoxBorder? border;
  final Color? textColor;

  const CustomAppButton({
    super.key,
    this.onTap,
    this.text,
    this.icon, // ✅ New
    this.style,
    this.buttonWidth,
    this.buttonHeight,
    this.maxWidth,
    this.maxHeight,
    this.bgColor,
    this.isLoading = false,
    this.borderRadius,
    this.padding,
    this.border,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    TextTheme t = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: borderRadius ?? Dimensions.kBorderRadius,
      child: Container(
        constraints: BoxConstraints(
          minWidth: buttonWidth ?? double.maxFinite,
          minHeight: buttonHeight ?? Dimensions.buttonHeight,
          maxWidth: maxWidth ?? double.maxFinite,
          maxHeight: maxHeight ?? Dimensions.buttonHeight,
        ),
        child: Ink(
          width: buttonWidth ?? double.maxFinite,
          height: buttonHeight ?? Dimensions.buttonHeight,
          padding:
              padding ??
              EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 12.h,
              ), // default padding
          decoration: BoxDecoration(
            border: border,
            color:
                bgColor ??
                (Get.isDarkMode
                    ? Colours.backgroundDark
                    : Colours.primaryGreen),
            borderRadius: borderRadius ?? Dimensions.kBorderRadius,
          ),
          child: Center(
            child:
                isLoading == true
                    ? Helpers.appLoader(color: Colours.textPrimaryLight)
                    : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[icon!, SizedBox(width: 8.w)],
                        Text(
                          text ?? "Continue",
                          style:
                              style ??
                              t.bodyLarge?.copyWith(
                                fontSize: 18.sp,
                                color:
                                    textColor ??
                                    (Get.isDarkMode
                                        ? Colours.textPrimaryLight
                                        : Colours.textPrimaryLight),
                              ),
                        ),
                      ],
                    ),
          ),
        ),
      ),
    );
  }
}
