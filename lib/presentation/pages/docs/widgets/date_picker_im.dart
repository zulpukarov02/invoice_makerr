import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

Future<DateTime?> showDatePickerIM({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDialog<DateTime>(
    barrierDismissible: true,
    context: context,
    barrierColor: Colors.black.withOpacity(0.4),
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
      child: _ImDatePickerSheetIM(
        initialDate: initialDate,
        firstDate: firstDate,
        lastDate: lastDate,
      ),
    ),
  );
}

class _ImDatePickerSheetIM extends StatefulWidget {
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  const _ImDatePickerSheetIM({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_ImDatePickerSheetIM> createState() => _ImDatePickerSheetIMState();
}

class _ImDatePickerSheetIMState extends State<_ImDatePickerSheetIM> {
  late DateTime _visibleMonth;
  late DateTime _selected;

  static const _weekdays = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  @override
  void initState() {
    super.initState();
    _selected = _clampDay(_dateOnly(widget.initialDate));
    _visibleMonth = DateTime(_selected.year, _selected.month, 1);
  }

  DateTime _clampDay(DateTime d) {
    if (d.isBefore(_dateOnly(widget.firstDate))) {
      return _dateOnly(widget.firstDate);
    }
    if (d.isAfter(_dateOnly(widget.lastDate))) {
      return _dateOnly(widget.lastDate);
    }
    return d;
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool _isInRange(DateTime d) {
    final dd = _dateOnly(d);
    return !dd.isBefore(_dateOnly(widget.firstDate)) &&
        !dd.isAfter(_dateOnly(widget.lastDate));
  }

  void _prevMonth() {
    final m = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);

    final firstMonth = DateTime(
      widget.firstDate.year,
      widget.firstDate.month,
      1,
    );
    if (m.isBefore(firstMonth)) return;
    setState(() => _visibleMonth = m);
  }

  void _nextMonth() {
    final m = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month, 1);
    if (m.isAfter(lastMonth)) return;
    setState(() => _visibleMonth = m);
  }

  @override
  Widget build(BuildContext context) {
    final monthTitle =
        '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}';

    final firstDayOfMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month,
      1,
    );
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;

    final firstWeekday = (firstDayOfMonth.weekday % 7);
    final totalCells = 42;

    return SafeArea(
      top: false,
      child: Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 12.w),
          padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 14.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(10.r),
                    onTap: () {},
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 6.h,
                      ),
                      child: Row(
                        children: [
                          Text(
                            monthTitle,
                            style: AppTypographyIM.bodyL
                                .c(AppColorsIM.textPrimary)
                                .copyWith(fontWeight: FontWeight.w700),
                          ),
                          SizedBox(width: 4.w),
                          Icon(
                            Icons.chevron_right,
                            size: 18.sp,
                            color: AppColorsIM.accentPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  _NavIconIM(icon: Icons.chevron_left, onTap: _prevMonth),
                  SizedBox(width: 10.w),
                  _NavIconIM(icon: Icons.chevron_right, onTap: _nextMonth),
                ],
              ),

              SizedBox(height: 8.h),

              Row(
                children: List.generate(7, (i) {
                  return Expanded(
                    child: Center(
                      child: Text(
                        _weekdays[i],
                        style: AppTypographyIM.captionS
                            .c(AppColorsIM.textSecondary)
                            .copyWith(
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: 4.h),
              SizedBox(
                height: 6 * 36.h,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisExtent: 44.h,
                  ),
                  itemCount: totalCells,
                  itemBuilder: (_, index) {
                    final dayNumber = index - firstWeekday + 1;

                    if (dayNumber < 1 || dayNumber > daysInMonth) {
                      return const SizedBox.shrink();
                    }

                    final date = DateTime(
                      _visibleMonth.year,
                      _visibleMonth.month,
                      dayNumber,
                    );
                    final enabled = _isInRange(date);
                    final selected = _isSameDay(date, _selected);

                    return GestureDetector(
                      onTap: enabled
                          ? () {
                              setState(() => _selected = _dateOnly(date));
                              Navigator.pop(context, _selected);
                            }
                          : null,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          width: 38.w,
                          height: 38.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected
                                ? AppColorsIM.accentPrimary.withValues(
                                    alpha: 0.12,
                                  )
                                : Colors.transparent,
                          ),
                          child: Text(
                            '$dayNumber',
                            style: AppTypographyIM.bodyS
                                .c(
                                  enabled
                                      ? (selected
                                            ? AppColorsIM.accentPrimary
                                            : AppColorsIM.textPrimary)
                                      : AppColorsIM.textSecondary.withOpacity(
                                          0.35,
                                        ),
                                )
                                .copyWith(
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIconIM extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavIconIM({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.all(6.r),
        child: Icon(icon, size: 24.sp, color: AppColorsIM.accentPrimary),
      ),
    );
  }
}
