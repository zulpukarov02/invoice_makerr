import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';

class SegmentedIM extends StatelessWidget {
  final DocTypeIM type;
  final ValueChanged<DocTypeIM> onChanged;

  const SegmentedIM({super.key, required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final isInvoice = type == DocTypeIM.invoice;

    final double toggleHeight = isTablet ? 40 : 38.h;
    final double toggleWidth = isTablet ? 260 : 230.w;
    final double sliderHeight = isTablet ? 32 : 32.h;

    return Container(
      width: toggleWidth,
      height: toggleHeight,
      padding: EdgeInsets.all(isTablet ? 4 : 4.r),
      decoration: BoxDecoration(
        color: AppColorsIM.tertiaryTertiaryOne,
        borderRadius: BorderRadius.circular(isTablet ? 12 : 12.r),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: isInvoice ? Alignment.centerLeft : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              child: Container(
                height: sliderHeight,
                decoration: BoxDecoration(
                  color: AppColorsIM.tertiaryTertiaryTwo,
                  borderRadius: BorderRadius.circular(isTablet ? 8 : 8.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),

          Row(
            children: [
              _btn(
                context,
                'Invoices',
                active: isInvoice,
                onTap: () => onChanged(DocTypeIM.invoice),
              ),
              _btn(
                context,
                'Estimates',
                active: !isInvoice,
                onTap: () => onChanged(DocTypeIM.estimate),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _btn(
    BuildContext context,
    String text, {
    required bool active,
    required VoidCallback onTap,
  }) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Colors.transparent),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),

            style: TextStyle(
              color: active
                  ? AppColorsIM.accentPrimary
                  : AppColorsIM.textSecondary,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              fontSize: isTablet ? 16 : 15.sp,
              fontFamily: 'Roboto',
              height: 1.1,
            ),
            child: Text(text),
          ),
        ),
      ),
    );
  }
}
