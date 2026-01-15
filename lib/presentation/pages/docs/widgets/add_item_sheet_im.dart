import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/docs/models/doc_item_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class AddItemSheetIM extends StatefulWidget {
  final DocItemIM? initial;
  const AddItemSheetIM({super.key, this.initial});

  @override
  State<AddItemSheetIM> createState() => _AddItemSheetIMState();
}

class _AddItemSheetIMState extends State<AddItemSheetIM> {
  final _nameC = TextEditingController();
  final _descC = TextEditingController();
  final _priceC = TextEditingController();
  final _qtyC = TextEditingController();

  ItemUnitIM _unit = ItemUnitIM.none;

  bool get _valid => _nameC.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();

    final i = widget.initial;
    if (i != null) {
      _nameC.text = i.name;
      _descC.text = i.description;
      _priceC.text = i.price == 0 ? '' : _fmtNum(i.price);
      _qtyC.text = i.qty == 0 ? '' : _fmtNum(i.qty);
      _unit = i.unit;
    }

    _nameC.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameC.dispose();
    _descC.dispose();
    _priceC.dispose();
    _qtyC.dispose();
    super.dispose();
  }

  String get _qtyLabel => switch (_unit) {
    ItemUnitIM.days => 'Quantity (day(s))',
    ItemUnitIM.hours => 'Quantity (hours)',
    ItemUnitIM.none => 'Quantity',
  };

  String _fmtNum(double v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s;
  }

  void _save() {
    final item = DocItemIM(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      name: _nameC.text.trim(),
      description: _descC.text.trim(),
      price: double.tryParse(_priceC.text.replaceAll(',', '.')) ?? 0,
      qty: double.tryParse(_qtyC.text.replaceAll(',', '.')) ?? 0,
      unit: _unit,
    );
    Navigator.pop(context, item);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: const Color(0x33535353),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                  ),
                  10.verticalSpace,

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Add item',
                          style: AppTypographyIM.headerM.c(
                            AppColorsIM.textPrimary,
                          ),
                        ),
                      ),
                      InkWell(
                        borderRadius: BorderRadius.circular(12.r),
                        onTap: () => Navigator.pop(context),
                        child: Padding(
                          padding: EdgeInsets.all(6.r),
                          child: Icon(
                            Icons.close,
                            size: 22.sp,
                            color: AppColorsIM.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  12.verticalSpace,

                  Align(
                    alignment: Alignment.centerLeft,
                    child: _UnitPillsIM(
                      value: _unit,
                      onChanged: (u) => setState(() => _unit = u),
                    ),
                  ),
                  12.verticalSpace,

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Item',
                      style: AppTypographyIM.captionM.c(
                        AppColorsIM.textSecondary,
                      ),
                    ),
                  ),
                  6.verticalSpace,

                  _FieldIM(
                    controller: _nameC,
                    hint: 'Name (required)',
                    showClear: _nameC.text.trim().isNotEmpty,
                    onClear: _nameC.clear,
                    onChanged: (_) => setState(() {}),
                  ),
                  8.verticalSpace,
                  _FieldIM(controller: _descC, hint: 'Description'),
                  10.verticalSpace,

                  Row(
                    children: [
                      Expanded(
                        child: _FieldIM(
                          controller: _priceC,
                          hint: 'Price',
                          keyboard: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            _DecimalMoneyFormatterIM(maxDecimals: 2),
                          ],
                        ),
                      ),
                      8.horizontalSpace,
                      Expanded(
                        child: _FieldIM(
                          controller: _qtyC,
                          hint: _qtyLabel,
                          keyboard: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            _DecimalMoneyFormatterIM(maxDecimals: 2),
                          ],
                        ),
                      ),
                    ],
                  ),

                  16.verticalSpace,

                  SizedBox(
                    height: 56.h,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _valid ? _save : null,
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
                        style: AppTypographyIM.headerS.c(Colors.white),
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
    );
  }
}

class _UnitPillsIM extends StatelessWidget {
  final ItemUnitIM value;
  final ValueChanged<ItemUnitIM> onChanged;

  const _UnitPillsIM({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget pill(ItemUnitIM u, String label) {
      final active = u == value;
      return InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: () => onChanged(u),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFE9EFFF) : const Color(0xFFF2F3F7),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            label,
            style: AppTypographyIM.bodyS
                .c(
                  active
                      ? AppColorsIM.accentPrimary
                      : AppColorsIM.textSecondary,
                )
                .copyWith(
                  fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        pill(ItemUnitIM.none, 'None'),
        8.horizontalSpace,
        pill(ItemUnitIM.days, 'Day(s)'),
        8.horizontalSpace,
        pill(ItemUnitIM.hours, 'Hours'),
      ],
    );
  }
}

class _FieldIM extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboard;
  final List<TextInputFormatter>? inputFormatters;

  final bool showClear;
  final VoidCallback? onClear;
  final ValueChanged<String>? onChanged;

  const _FieldIM({
    required this.controller,
    required this.hint,
    this.keyboard = TextInputType.text,
    this.inputFormatters,
    this.showClear = false,
    this.onClear,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F7),
        borderRadius: BorderRadius.circular(12.r),
      ),
      alignment: Alignment.center,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboard,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              style: AppTypographyIM.bodyS.c(AppColorsIM.textPrimary),
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: hint,
                hintStyle: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
              ),
            ),
          ),
          if (showClear)
            InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onClear,
              child: Padding(
                padding: EdgeInsets.all(6.r),
                child: Icon(
                  Icons.close,
                  size: 18.sp,
                  color: AppColorsIM.textSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DecimalMoneyFormatterIM extends TextInputFormatter {
  final int maxDecimals;
  _DecimalMoneyFormatterIM({required this.maxDecimals});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(',', '.');

    if (text.isEmpty) return newValue.copyWith(text: '');

    if (!RegExp(r'^[0-9.]*$').hasMatch(text)) return oldValue;

    final dots = '.'.allMatches(text).length;
    if (dots > 1) return oldValue;

    if (text.contains('.')) {
      final parts = text.split('.');
      if (parts.length == 2 && parts[1].length > maxDecimals) return oldValue;
    }

    return newValue.copyWith(text: text);
  }
}
