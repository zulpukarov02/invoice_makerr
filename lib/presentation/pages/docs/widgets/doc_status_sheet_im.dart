import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/docs/models/doc_status_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class DocStatusSheetIM extends StatelessWidget {
  final DocStatusIM current;
  const DocStatusSheetIM({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SafeArea(
        top: false,
        bottom: false,
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColorsIM.mainBackgroundOne,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: const Color(0x66535353),
                  borderRadius: BorderRadius.circular(2.5.r),
                ),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_title(context)} Status',
                      style: AppTypographyIM.headerM,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      size: 24.sp,
                      color: AppColorsIM.textSecondary,
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose the status for this invoice',
                  style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
                ),
              ),
              SizedBox(height: 12.h),
              Container(
                color: AppColorsIM.tertiaryTertiaryThird,
                child: Column(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context, DocStatusIM.paid),
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        height: 58.h,
                        alignment: Alignment.center,
                        child: Text(
                          'Paid',
                          style: AppTypographyIM.headerS.c(
                            AppColorsIM.accentPrimary,
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context, DocStatusIM.unpaid),
                      borderRadius: BorderRadius.circular(16.r),
                      child: Container(
                        height: 58.h,
                        alignment: Alignment.center,
                        child: Text(
                          'Unpaid',
                          style: AppTypographyIM.headerS.c(
                            AppColorsIM.systemOne,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              12.verticalSpace,
              Container(
                color: AppColorsIM.tertiaryTertiaryThird,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(16.r),
                  child: Container(
                    height: 58.h,
                    alignment: Alignment.center,
                    child: Text(
                      'Cancel',
                      style: AppTypographyIM.headerS.c(AppColorsIM.textPrimary),
                    ),
                  ),
                ),
              ),
              20.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }

  String _title(BuildContext context) =>
      'Invoice'; 
}
