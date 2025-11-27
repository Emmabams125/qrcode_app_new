import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:get/get.dart';

import 'package:qrcode_app/style/colours.dart';

import 'dimensions.dart';

class Helpers {
  /// hide keyboard automatically when click anywhere in screen
  static hideKeyboard() {
    return FocusManager.instance.primaryFocus?.unfocus();
  }

  static notFound({double? top}) {
    return Center(
      child: Container(
        margin: EdgeInsets.only(top: top ?? Dimensions.screenHeight * .25),
        height: 240.h,
        width: 240.h,
        // child: Image.asset(
        //   Get.isDarkMode
        //       ? "$rootImageDir/not_found_dark.png"
        //       : "$rootImageDir/not_found.png",
        //   fit: BoxFit.cover,
        // ),
      ),
    );
  }

  /// SHOW VALIDATION ERROR DIALOG
  static showSnackBar({
    String msg = "Field must not be empty!",
    String title = "Error!",
    int? durationTime = 3,
    Widget? icon,
    Widget? titleText,
    Widget? messageText,
    Color? textColor,
    Color? bgColor,
    SnackPosition? snackPosition = SnackPosition.TOP,
  }) {
    if (!Get.isSnackbarOpen)
      Get.snackbar(
        title,
        titleText: titleText,
        msg,
        snackPosition: snackPosition,
        messageText: messageText,
        colorText: textColor ?? Colours.textPrimaryLight,
        backgroundColor:
            bgColor == null
                ? title == 'Failed' ||
                        title == 'Error!' ||
                        title == 'Error' ||
                        title == 'error'
                    ? Colours.errorRed
                    : Colours.accentGreen
                : bgColor,
        duration: Duration(seconds: durationTime!),
      );
  }

  static appLoader({Color? color}) {
    return Center(
      child: CircularProgressIndicator(
        color: color ?? Colours.textPrimaryLight,
      ),
    );
  }
}

extension StringExtension on String {
  String toCapital() {
    if (isEmpty) {
      return this;
    }
    return this[0].toUpperCase() + substring(1);
  }
}
