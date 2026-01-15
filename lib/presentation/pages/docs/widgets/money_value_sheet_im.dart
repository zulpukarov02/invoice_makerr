import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/docs/models/money_value_im.dart';
import 'package:invoice_maker/presentation/components/fields_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

enum MoneySheetModeIM { discount, tax, shipping }

enum _DiscountKindIM { percent, fixed }

enum _TaxKindIM { exclusive, inclusive }

class MoneyValueSheetIM extends StatefulWidget {
  final MoneySheetModeIM mode;
  final MoneyValueIM? initial;

  const MoneyValueSheetIM({super.key, required this.mode, this.initial});

  @override
  State<MoneyValueSheetIM> createState() => _MoneyValueSheetIMState();
}

class _MoneyValueSheetIMState extends State<MoneyValueSheetIM> {
  final _c = TextEditingController();

  _DiscountKindIM _discountKind = _DiscountKindIM.percent;
  _TaxKindIM _taxKind = _TaxKindIM.exclusive;

  bool get _hasValue => _c.text.trim().isNotEmpty;
  String get _title => switch (widget.mode) {
    MoneySheetModeIM.discount => 'Discount',
    MoneySheetModeIM.tax => 'Tax',
    MoneySheetModeIM.shipping => 'Shipping',
  };

  @override
  void initState() {
    super.initState();

    _applyInitial(widget.initial);

    _c.addListener(() => setState(() {}));
  }

  void _applyInitial(MoneyValueIM? v) {
    if (v == null) return;

    final num? maybe = _tryExtractNumber(v);
    if (maybe != null && maybe > 0) {
      _c.text = _formatNumber(maybe.toDouble());
    }
  }

  num? _tryExtractNumber(MoneyValueIM v) {
    try {
      final dyn = v as dynamic;
      if (dyn.value is num) return dyn.value as num;
      if (dyn.amount is num) return dyn.amount as num;
      return null;
    } catch (_) {
      return null;
    }
  }

  String _formatNumber(double d) {
    if (d == d.roundToDouble()) return d.toStringAsFixed(0);
    return d.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _onSave() {
    final raw = _c.text.trim().replaceAll(',', '.');
    final value = double.tryParse(raw) ?? 0;
    if (value <= 0) return;

    final result = _buildResult(value);

    Navigator.pop(context, result);
  }

  MoneyValueIM _buildResult(double value) {
    switch (widget.mode) {
      case MoneySheetModeIM.discount:
        return MoneyValueIM(
          kind: _discountKind == _DiscountKindIM.percent
              ? ValueKindIM.percent
              : ValueKindIM.fixed,
          value: value,
        );

      case MoneySheetModeIM.tax:
        return MoneyValueIM(kind: ValueKindIM.percent, value: value);

      case MoneySheetModeIM.shipping:
        return MoneyValueIM(kind: ValueKindIM.fixed, value: value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final currencySymbol = context.select(
      (SettingsCubitIM c) => c.state.currencySymbol,
    );

    return Material(
      color: Colors.transparent,
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.opaque,
        child: SafeArea(
          top: false,
          bottom: false,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Container(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
              decoration: BoxDecoration(
                color: AppColorsIM.mainBackgroundOne,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              ),
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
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
                    18.verticalSpace,
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _title,
                            style: AppTypographyIM.headerM.c(
                              AppColorsIM.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close,
                            size: 22.sp,
                            color: AppColorsIM.textSecondary,
                          ),
                        ),
                      ],
                    ),

                    18.verticalSpace,

                    if (widget.mode == MoneySheetModeIM.discount) ...[
                      _SegmentRowIM(
                        labels: ['%', currencySymbol],
                        selectedIndex: _discountKind == _DiscountKindIM.percent
                            ? 0
                            : 1,
                        onSelect: (i) => setState(() {
                          _discountKind = i == 0
                              ? _DiscountKindIM.percent
                              : _DiscountKindIM.fixed;
                        }),
                      ),
                      12.verticalSpace,
                    ],

                    if (widget.mode == MoneySheetModeIM.tax) ...[
                      _SegmentRowIM(
                        labels: const ['Exclusive', 'Inclusive'],
                        selectedIndex: _taxKind == _TaxKindIM.exclusive ? 0 : 1,
                        onSelect: (i) => setState(() {
                          _taxKind = i == 0
                              ? _TaxKindIM.exclusive
                              : _TaxKindIM.inclusive;
                        }),
                      ),
                      12.verticalSpace,
                    ],

                    TextFieldIM(
                      controller: _c,
                      hint: 'e.g. 20',
                      numbersOnly: true,
                    ),
                    12.verticalSpace,

                    SizedBox(
                      height: 58.h,
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _hasValue ? _onSave : null,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: AppColorsIM.accentPrimary,
                          disabledBackgroundColor: AppColorsIM.textSecondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        child: Text(
                          'Save',
                          style: AppTypographyIM.headerS.c(
                            AppColorsIM.mainBackgroundOne,
                          ),
                        ),
                      ),
                    ),

                    6.verticalSpace,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentRowIM extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _SegmentRowIM({
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(labels.length, (i) {
        final active = i == selectedIndex;
        return Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: InkWell(
            borderRadius: BorderRadius.circular(8.r),
            onTap: () => onSelect(i),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: active
                    ? AppColorsIM.tertiaryTertiaryTwo
                    : AppColorsIM.tertiaryTertiaryOne,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                labels[i],
                style: AppTypographyIM.bodyL
                    .c(
                      active
                          ? AppColorsIM.accentPrimary
                          : AppColorsIM.textSecondary,
                    )
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        );
      }),
    );
  }
}
