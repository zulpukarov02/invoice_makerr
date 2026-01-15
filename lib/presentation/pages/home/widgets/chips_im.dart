import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/presentation/pages/home/home_filter_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';

class ChipsIM extends StatelessWidget {
  final DocTypeIM type;
  final HomeStatusFilterIM current;
  final ValueChanged<HomeStatusFilterIM> onChanged;

  const ChipsIM({
    super.key,
    required this.type,
    required this.current,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final tAll = type == DocTypeIM.invoice ? 'All invoices' : 'All estimates';

    return Row(
      children: [
        _chip(
          context,
          text: tAll,
          active: current == HomeStatusFilterIM.all,
          onTap: () => onChanged(HomeStatusFilterIM.all),
        ),
        SizedBox(width: isTablet ? 8 : 8.w),
        _chip(
          context,
          text: 'Unpaid',
          active: current == HomeStatusFilterIM.unpaid,
          onTap: () => onChanged(HomeStatusFilterIM.unpaid),
        ),
        SizedBox(width: isTablet ? 8 : 8.w),
        _chip(
          context,
          text: 'Paid',
          active: current == HomeStatusFilterIM.paid,
          onTap: () => onChanged(HomeStatusFilterIM.paid),
        ),
      ],
    );
  }

  Widget _chip(
    BuildContext context, {
    required String text,
    required bool active,
    required VoidCallback onTap,
  }) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(isTablet ? 10 : 10.r),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 12 : 12.w,
          vertical: isTablet ? 8 : 8.h,
        ),
        decoration: BoxDecoration(
          color: active
              ? AppColorsIM.tertiaryTertiaryTwo
              : AppColorsIM.tertiaryTertiaryThird,
          borderRadius: BorderRadius.circular(isTablet ? 10 : 10.r),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active
                ? AppColorsIM.accentPrimary
                : AppColorsIM.textSecondary,
            fontSize: isTablet ? 12 : 12.sp,
            fontFamily: 'Roboto',
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
