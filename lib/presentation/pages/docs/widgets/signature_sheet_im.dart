import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';
import 'package:signature/signature.dart';

class SignatureSheetIM extends StatefulWidget {
  final String? initialBase64;
  const SignatureSheetIM({super.key, this.initialBase64});

  @override
  State<SignatureSheetIM> createState() => _SignatureSheetIMState();
}

class _SignatureSheetIMState extends State<SignatureSheetIM> {
  late final SignatureController _c;

  @override
  void initState() {
    super.initState();
    _c = SignatureController(penStrokeWidth: 3, penColor: Colors.black)
      ..addListener(() => setState(() {}));
  }

  bool get _canSave => _c.isNotEmpty;

  Future<void> _save() async {
    final bytes = await _c.toPngBytes();
    if (bytes == null) return;
    Navigator.pop(context, base64Encode(bytes));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SafeArea(
        top: false,
        bottom: false,
        child: Container(
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 14.h),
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
              SizedBox(height: 14.h),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Add Your Signature',
                      textAlign: TextAlign.left,
                      style: AppTypographyIM.headerM.c(AppColorsIM.textPrimary),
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
                  'Your signature will appear on the invoice or estimate you create.',
                  style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
                ),
              ),
              SizedBox(height: 12.h),

              Container(
                height: 185.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColorsIM.tertiaryTertiaryThird,
                  borderRadius: BorderRadius.circular(16.r),
                ),

                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Padding(
                        padding: EdgeInsets.all(12.w),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Signature(
                            controller: _c,
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                      ),
                    ),

                    Positioned.fill(
                      child: IgnorePointer(
                        child: Padding(
                          padding: EdgeInsets.all(12.w),
                          child: CustomPaint(
                            painter: DashedRRectPainterIM(
                              color: AppColorsIM.textSecondary,
                              strokeWidth: 2,
                              dash: 12,
                              gap: 10,
                              radius: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 12.h),

              SizedBox(
                height: 58.h,
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _canSave ? _save : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _canSave
                        ? AppColorsIM.accentPrimary
                        : AppColorsIM.textSecondary,
                    disabledBackgroundColor: AppColorsIM.textSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Save',
                    style: AppTypographyIM.headerS.c(
                      AppColorsIM.mainBackgroundOne,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10.h),
            ],
          ),
        ),
      ),
    );
  }
}

class DashedRRectPainterIM extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double radius;

  DashedRRectPainterIM({
    required this.color,
    this.strokeWidth = 1,
    this.dash = 10,
    this.gap = 8,
    this.radius = 16,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dash;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedRRectPainterIM oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap ||
        oldDelegate.radius != radius;
  }
}
