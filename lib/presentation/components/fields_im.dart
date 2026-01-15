import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:flutter/services.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class TextFieldIM extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  final bool showClear;
  final VoidCallback? onClear;

  final bool numbersOnly;

  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  const TextFieldIM({
    super.key,
    required this.controller,
    required this.hint,
    this.showClear = false,
    this.onClear,
    this.numbersOnly = false,
    this.keyboardType,
    this.textInputAction,
  });

  @override
  Widget build(BuildContext context) {
    final type =
        keyboardType ??
        (numbersOnly ? TextInputType.number : TextInputType.text);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColorsIM.tertiaryTertiaryThird,
        borderRadius: BorderRadius.circular(12.r),
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTypographyIM.bodyS.c(AppColorsIM.textPrimary),
              cursorColor: AppColorsIM.accentPrimary,

              keyboardType: type,
              textInputAction: textInputAction,

              inputFormatters: numbersOnly
                  ? [FilteringTextInputFormatter.digitsOnly]
                  : null,

              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: hint,
                hintStyle: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
              ),
            ),
          ),
          if (showClear)
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close,
                size: 24.sp,
                color: AppColorsIM.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class DateField extends StatelessWidget {
  final String hint;
  final String value;
  final VoidCallback onTap;

  const DateField({
    super.key,
    required this.hint,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value.trim().isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColorsIM.tertiaryTertiaryThird,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hasValue ? value : hint,
                style: AppTypographyIM.bodyS.c(
                  hasValue
                      ? AppColorsIM.textPrimary
                      : AppColorsIM.textSecondary,
                ),
              ),
            ),
            Icon(
              CupertinoIcons.calendar,
              size: 20.sp,
              color: AppColorsIM.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
