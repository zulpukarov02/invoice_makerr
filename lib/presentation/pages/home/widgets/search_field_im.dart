import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class SearchBarIM extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onCancel;

  const SearchBarIM({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final focused = focusNode.hasFocus;
    final hasText = controller.text.trim().isNotEmpty;
    final active = focused || hasText;

    return Row(
      children: [
        Expanded(
          child: Container(
            height: isTablet ? 44 : 44.h,
            decoration: BoxDecoration(
              color: AppColorsIM.tertiaryTertiaryThird,
              borderRadius: BorderRadius.circular(isTablet ? 12 : 12.r),
            ),
            padding: EdgeInsets.only(
              left: isTablet ? 12 : 12.w,
              right: isTablet ? 6 : 6.w,
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.search,
                  size: isTablet ? 20 : 20.sp,
                  color: AppColorsIM.textSecondary,
                ),
                SizedBox(width: isTablet ? 8 : 8.w),

                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    textInputAction: TextInputAction.search,
                    cursorColor: AppColorsIM.accentPrimary,
                    decoration: InputDecoration(
                      hintText: 'Search by client name...',
                      hintStyle: AppTypographyIM.bodyS.copyWith(
                        color: AppColorsIM.textSecondary,
                        fontSize: isTablet ? 14 : 14.sp,
                      ),
                      border: InputBorder.none,
                      isCollapsed: true,
                    ),
                  ),
                ),

                AnimatedOpacity(
                  opacity: hasText ? 1 : 0,
                  duration: const Duration(milliseconds: 120),
                  child: IgnorePointer(
                    ignoring: !hasText,
                    child: IconButton(
                      onPressed: controller.clear,
                      icon: Icon(
                        Icons.close,
                        size: isTablet ? 20 : 20.sp,
                        color: AppColorsIM.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: active ? (isTablet ? 96 : 86.w) : 0,
          child: active
              ? Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTablet ? 8 : 8.w,
                      ),
                      minimumSize: const Size(0, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: AppColorsIM.accentPrimary,
                    ),
                    child: Text(
                      'Cancel',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: AppTypographyIM.headerS,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
