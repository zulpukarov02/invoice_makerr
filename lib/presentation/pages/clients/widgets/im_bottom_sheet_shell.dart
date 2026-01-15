import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IMBottomSheetShell extends StatelessWidget {
  const IMBottomSheetShell({
    super.key,
    required this.child,
    this.topRadius,
    this.useKeyboardInset = true,
  });

  final Widget child;
  final double? topRadius;
  final bool useKeyboardInset;

  @override
  Widget build(BuildContext context) {
    final inset = useKeyboardInset
        ? MediaQuery.of(context).viewInsets.bottom
        : 0.0;

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(topRadius ?? 28.r),
            ),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12.r,
                spreadRadius: 0,
                offset: Offset(0, -0.h),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
