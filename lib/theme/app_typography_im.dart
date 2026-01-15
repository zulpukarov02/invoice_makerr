import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

abstract class AppTypographyIM {
  static const String _font = 'Roboto';

  static TextStyle get headerL => TextStyle(
    fontFamily: _font,
    fontSize: 32.sp,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get headerM => TextStyle(
    fontFamily: _font,
    fontSize: 24.sp,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get headerS => TextStyle(
    fontFamily: _font,
    fontSize: 18.sp,
    height: 28 / 18,
    fontWeight: FontWeight.w500,
  );

  static TextStyle get bodyL => TextStyle(
    fontFamily: _font,
    fontSize: 16.sp,
    height: 24 / 16,
    fontWeight: FontWeight.w600,
  );

  static TextStyle get bodyM => TextStyle(
    fontFamily: _font,
    fontSize: 16.sp,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get bodyS => TextStyle(
    fontFamily: _font,
    fontSize: 14.sp,
    height: 20 / 14,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get captionL => TextStyle(
    fontFamily: _font,
    fontSize: 12.sp,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
  );

  static TextStyle get captionM => TextStyle(
    fontFamily: _font,
    fontSize: 12.sp,
    height: 16 / 12,
    fontWeight: FontWeight.w400,
  );

  static TextStyle get captionS => TextStyle(
    fontFamily: _font,
    fontSize: 10.sp,
    height: 14 / 10,
    fontWeight: FontWeight.w400,
  );
}

extension AppTextStyleX on TextStyle {
  TextStyle c(Color color) => copyWith(color: color);
  TextStyle w(FontWeight weight) => copyWith(fontWeight: weight);
  TextStyle s(double sizeSp) => copyWith(fontSize: sizeSp.sp);
  TextStyle h(double height) => copyWith(height: height);
}
