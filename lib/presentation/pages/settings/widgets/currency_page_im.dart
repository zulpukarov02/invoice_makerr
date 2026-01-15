import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';

import '../../../../theme/app_colors_im.dart';

class CurrencyPageIM extends StatefulWidget {
  const CurrencyPageIM({super.key});

  @override
  State<CurrencyPageIM> createState() => _CurrencyPageIMState();
}

class _CurrencyPageIMState extends State<CurrencyPageIM> {
  static const _boxName = 'settings';

  final _searchC = TextEditingController();
  String _selectedCode = '';

  final List<_CurrencyIM> _all = const [
    _CurrencyIM(symbol: r'$', name: 'US Dollar', code: 'USD'),
    _CurrencyIM(symbol: '€', name: 'Euro', code: 'EUR'),
    _CurrencyIM(symbol: '£', name: 'British Pound', code: 'GBP'),
    _CurrencyIM(symbol: '¥', name: 'Japanese Yen', code: 'JPY'),
    _CurrencyIM(symbol: '₩', name: 'South Korean Won', code: 'KRW'),
    _CurrencyIM(symbol: '₣', name: 'Swiss Franc', code: 'CHF'),
    _CurrencyIM(symbol: 'zł', name: 'Polish Zloty', code: 'PLN'),
    _CurrencyIM(symbol: 'kr', name: 'Swedish Krona', code: 'SEK'),
    _CurrencyIM(symbol: '₽', name: 'Russian Ruble', code: 'RUB'),
    _CurrencyIM(symbol: 'Rs', name: 'Indian Rupee', code: 'INR'),
    _CurrencyIM(symbol: 'TL', name: 'Turkish Lira', code: 'TRY'),
    _CurrencyIM(symbol: '₸', name: 'Kazakhstani Tenge', code: 'KZT'),
  ];

  Box get _box => Hive.box(_boxName);

  @override
  void initState() {
    super.initState();
    _selectedCode = (_box.get('currency_code') ?? 'USD') as String;
    _searchC.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  List<_CurrencyIM> get _filtered {
    final q = _searchC.text.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all.where((c) {
      return c.code.toLowerCase().contains(q) ||
          c.name.toLowerCase().contains(q) ||
          c.symbol.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _select(_CurrencyIM c) async {
    await context.read<SettingsCubitIM>().setCurrency(
      code: c.code,
      symbol: c.symbol,
      name: c.name,
    );

    if (mounted) Navigator.pop(context, c.code);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsIM.mainBackgroundOne,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
              child: Row(
                children: [
                  SizedBox(
                    width: 44.w,
                    height: 44.w,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        size: 20.sp,
                        color: AppColorsIM.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Currency',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.56,
                        color: AppColorsIM.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(width: 44.w, height: 44.w),
                ],
              ),
            ),

            SizedBox(height: 8.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                height: 44.h,
                decoration: BoxDecoration(
                  color: AppColorsIM.tertiaryTertiaryThird,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.only(left: 12.w, right: 4.w),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      size: 20.sp,
                      color: AppColorsIM.textSecondary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: TextField(
                        controller: _searchC,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          height: 1.43,
                          color: AppColorsIM.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search currency',
                          hintStyle: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                            height: 1.43,
                            color: AppColorsIM.textSecondary,
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                    if (_searchC.text.isNotEmpty)
                      IconButton(
                        onPressed: _searchC.clear,
                        icon: Icon(
                          Icons.close,
                          size: 20.sp,
                          color: AppColorsIM.textSecondary,
                        ),
                      )
                    else
                      SizedBox(width: 40.w),
                  ],
                ),
              ),
            ),

            SizedBox(height: 12.h),

            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                itemCount: _filtered.length,
                separatorBuilder: (_, __) => SizedBox(height: 8.h),
                itemBuilder: (context, i) {
                  final c = _filtered[i];
                  final active = c.code == _selectedCode;

                  return Material(
                    color: AppColorsIM.tertiaryTertiaryThird,
                    borderRadius: BorderRadius.circular(12.r),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () => _select(c),
                      child: Container(
                        height: 44.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          border: active
                              ? Border.all(
                                  color: AppColorsIM.accentPrimary,
                                  width: 1.w,
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Text(
                              c.symbol,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                height: 1.50,
                                color: AppColorsIM.textPrimary,
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Expanded(
                              child: Text(
                                c.name,
                                style: TextStyle(
                                  fontFamily: 'Roboto',
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w400,
                                  height: 1.50,
                                  color: AppColorsIM.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              c.code,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w400,
                                height: 1.43,
                                color: AppColorsIM.textSecondary,
                              ),
                            ),
                            if (active) ...[
                              SizedBox(width: 8.w),
                              Icon(
                                Icons.check,
                                size: 18.sp,
                                color: AppColorsIM.accentPrimary,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyIM {
  final String symbol;
  final String name;
  final String code;
  const _CurrencyIM({
    required this.symbol,
    required this.name,
    required this.code,
  });
}
