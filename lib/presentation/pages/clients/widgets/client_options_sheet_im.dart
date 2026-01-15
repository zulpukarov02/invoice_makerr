import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'im_bottom_sheet_shell.dart';

class ClientOptionsSheetIM extends StatelessWidget {
  final ClientModelIM client;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ClientOptionsSheetIM({
    super.key,
    required this.client,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return IMBottomSheetShell(
      topRadius: 28.r,
      useKeyboardInset: false,
      child: Padding(
        padding: EdgeInsets.only(top: 8.h, left: 16.w, right: 16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 36.w,
              height: 5.h,
              decoration: ShapeDecoration(
                color: const Color(0x66535353),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2.50.r),
                ),
              ),
            ),
            SizedBox(height: 12.h),

            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Client Options',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 24.sp,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w700,
                          height: 1.33,
                        ),
                      ),
                    ),
                    IconButton(
                      padding: EdgeInsets.all(10.w),
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.close,
                        size: 24.sp,
                        color: const Color(0xFFA1A7BA),
                      ),
                    ),
                  ],
                ),
                Text(
                  'Choose an action for this client',
                  style: TextStyle(
                    color: const Color(0xFFA1A7BA),
                    fontSize: 14.sp,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                    height: 1.43,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),

            Container(
              clipBehavior: Clip.antiAlias,
              decoration: ShapeDecoration(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28.r),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _OptionRowIM(
                    title: 'Edit',
                    color: const Color(0xFF4775FF),
                    onTap: onEdit,
                  ),
                  Container(height: 0.5.h, color: const Color(0xFFEBF0FF)),
                  _OptionRowIM(
                    title: 'Delete',
                    color: const Color(0xFFFF383C),
                    onTap: onDelete,
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            SizedBox(
              width: double.infinity,
              height: 58.h,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF9F8F8),
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                child: Text(
                  'Cancel',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 18.sp,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                    height: 1.56,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _OptionRowIM extends StatelessWidget {
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _OptionRowIM({
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF9F8F8),
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          height: 58.h,
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
          child: Center(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 18.sp,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w500,
                height: 1.56,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
