import 'package:flutter/material.dart';
import 'package:qrcode_app/style/colours.dart';
import 'package:qrcode_app/style/text.dart';

class QrattendLogo extends StatelessWidget {
  const QrattendLogo({super.key, this.style, this.fontSize});

  final TextStyle? style;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: 'Qr',
        style: (style ?? AppTextStyles.appLogo(context)).copyWith(
          fontSize: fontSize ?? 22,
          color: Colours.textPrimaryDark,
        ),
        children: const [
          TextSpan(text: 'Attend', style: TextStyle(color: Colors.green)),
        ],
      ),
    );
  }
}
