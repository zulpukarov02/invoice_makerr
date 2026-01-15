import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';

class LoadingDotsIM extends StatefulWidget {
  const LoadingDotsIM({super.key});

  @override
  State<LoadingDotsIM> createState() => _LoadingDotsIMState();
}

class _LoadingDotsIMState extends State<LoadingDotsIM>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = (_c.value * 3).floor() % 3;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final active = i == t;
            return Container(
              margin: EdgeInsets.symmetric(horizontal: isTablet ? 4 : 4.w),
              width: isTablet ? 8 : 8.w,
              height: isTablet ? 8 : 8.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColorsIM.accentPrimary.withOpacity(active ? 1 : 0.35),
              ),
            );
          }),
        );
      },
    );
  }
}
