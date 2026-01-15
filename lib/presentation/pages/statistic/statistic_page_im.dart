import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/docs/create_doc_page_im.dart';
import 'package:invoice_maker/presentation/pages/docs/preview_doc_page_im.dart';
import 'package:invoice_maker/presentation/pages/statistic/widgets/invoice_export_service_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_state_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'widgets/opened_date_page_im.dart';
import 'widgets/stats_helpers_im.dart';

enum _StatsTab { calendar, quarterly }

class StatisticPageIM extends StatefulWidget {
  const StatisticPageIM({super.key, this.previewBuilder});
  final DocPreviewBuilderIM? previewBuilder;
  @override
  State<StatisticPageIM> createState() => _StatisticPageIMState();
}

class _StatisticPageIMState extends State<StatisticPageIM> {
  Future<void> _exportAllInvoicesCsv() async {
    try {
      final docs = context.read<DocsCubitIM>().state.docs;
      final clients = context.read<ClientsCubitIM>().state.clients;
      final currencySymbol = context
          .read<SettingsCubitIM>()
          .state
          .currencySymbol;

      final clientNameById = <String, String>{
        for (final c in clients)
          c.id: (c.name.trim().isEmpty ? 'Client' : c.name.trim()),
      };

      await InvoiceExportServiceIM.shareInvoicesCsv(
        docs: docs,
        clientNameById: clientNameById,
        currencySymbol: currencySymbol,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  _StatsTab _tab = _StatsTab.calendar;

  DateTime _focusedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  DateTime? _selectedDay;

  int _focusedYear = DateTime.now().year;

  Future<void> _openEdit(BuildContext context, DocModelIM doc) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateDocPageIM(type: doc.type, docToEdit: doc),
      ),
    );

    if (!mounted) return;

    context.read<DocsCubitIM>().load();
  }

  Future<void> _openPreviewAndEdit(BuildContext context, DocModelIM doc) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewDocPageIM(doc: doc, isNew: false),
      ),
    );
    if (!mounted) return;
    context.read<DocsCubitIM>().load();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    final currencySymbol = context.select(
      (SettingsCubitIM c) => c.state.currencySymbol,
    );

    final clients = context.select((ClientsCubitIM c) => c.state.clients);
    final clientNameById = {
      for (final c in clients)
        c.id: c.name.trim().isEmpty ? 'Client' : c.name.trim(),
    };

    return BlocBuilder<DocsCubitIM, DocsStateIM>(
      builder: (context, docsState) {
        final docs = docsState.docs;

        final monthTotal = sumMonthTotalAllDocs(docs, _focusedMonth);
        final monthTotalText = money(monthTotal, symbol: currencySymbol);

        final body = docsState.loading
            ? const Center(child: CupertinoActivityIndicator())
            : SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: isTablet ? 760 : 620),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: EdgeInsets.fromLTRB(
                              16.w,
                              12.h,
                              16.w,
                              12.h,
                            ),
                            children: [
                              _TopTabs(
                                tab: _tab,
                                onChanged: (t) => setState(() => _tab = t),
                                onExport: _exportAllInvoicesCsv,
                              ),
                              SizedBox(height: 12.h),
                              if (_tab == _StatsTab.calendar)
                                _CalendarSection(
                                  focusedMonth: _focusedMonth,
                                  selectedDay: _selectedDay,
                                  docs: docs,
                                  currencySymbol: currencySymbol,
                                  onPrevMonth: () => setState(() {
                                    _focusedMonth = addMonths(
                                      _focusedMonth,
                                      -1,
                                    );
                                    _selectedDay = null;
                                  }),
                                  onNextMonth: () => setState(() {
                                    _focusedMonth = addMonths(_focusedMonth, 1);
                                    _selectedDay = null;
                                  }),

                                  onDayTap: (day, dayDocs) async {
                                    setState(() => _selectedDay = day);
                                    await Navigator.of(context).push(
                                      CupertinoPageRoute(
                                        builder: (_) => OpenedDatePageIM(
                                          date: day,
                                          docs: dayDocs,
                                          currencySymbol: currencySymbol,
                                          clientNameById: clientNameById,

                                          onOpenDoc: (d) =>
                                              _openPreviewAndEdit(context, d),

                                          onDelete: (d) {
                                            context.read<DocsCubitIM>().delete(
                                              d.id,
                                            );
                                          },

                                          onEdit: (d) => _openEdit(context, d),
                                        ),
                                      ),
                                    );
                                  },
                                  onExportAll: () =>
                                      InvoiceExportServiceIM.shareInvoicesPdf(
                                        context: context,
                                        docs: docs,
                                        currencySymbol: currencySymbol,
                                        clientNameById: clientNameById,
                                      ),
                                )
                              else
                                _QuarterlySection(
                                  year: _focusedYear,
                                  docs: docs,
                                  currencySymbol: currencySymbol,
                                  onPrevYear: () =>
                                      setState(() => _focusedYear -= 1),
                                  onNextYear: () =>
                                      setState(() => _focusedYear += 1),
                                  onExportAll: () =>
                                      InvoiceExportServiceIM.shareInvoicesPdf(
                                        context: context,
                                        docs: docs,
                                        currencySymbol: currencySymbol,
                                        clientNameById: clientNameById,
                                      ),
                                ),
                            ],
                          ),
                        ),

                        if (_tab == _StatsTab.calendar)
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                            child: _TotalRowIM(
                              label: 'Total',
                              value: monthTotalText,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );

        return Scaffold(backgroundColor: Colors.white, body: body);
      },
    );
  }
}

class _TopTabs extends StatelessWidget {
  const _TopTabs({
    required this.tab,
    required this.onChanged,
    required this.onExport,
  });

  final _StatsTab tab;
  final ValueChanged<_StatsTab> onChanged;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: SizedBox(
          width: 393,
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 44, height: 44),
                Container(
                  height: 44,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F7FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _segBtn(
                        text: 'Calendar',
                        active: tab == _StatsTab.calendar,
                        onTap: () => onChanged(_StatsTab.calendar),
                        activeText: const Color(0xFF4775FF),
                        inactiveText: const Color(0xFFA1A7BA),
                      ),
                      _segBtn(
                        text: 'Quarterly Stats',
                        active: tab == _StatsTab.quarterly,
                        onTap: () => onChanged(_StatsTab.quarterly),
                        activeText: const Color(0xFF4775FF),
                        inactiveText: const Color(0xFFA1A7BA),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onExport,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Image.asset(
                        'assets/icons/import.png',
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _segBtn({
    required String text,
    required bool active,
    required VoidCallback onTap,
    required Color activeText,
    required Color inactiveText,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: active ? const Color(0xFFEBF0FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: active ? activeText : inactiveText,
            fontSize: 16,
            fontFamily: 'Roboto',
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            height: 1.50,
          ),
        ),
      ),
    );
  }
}

class _CalendarSection extends StatelessWidget {
  const _CalendarSection({
    required this.focusedMonth,
    required this.selectedDay,
    required this.docs,
    required this.currencySymbol,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onDayTap,
    required this.onExportAll,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDay;
  final List<DocModelIM> docs;
  final String currencySymbol;

  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final void Function(DateTime day, List<DocModelIM> dayDocs) onDayTap;
  final VoidCallback onExportAll;

  @override
  Widget build(BuildContext context) {
    final grid = buildMonthGrid(focusedMonth);
    final byDay = groupDocsByDayAll(docs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: monthTitle(focusedMonth),
          onPrev: onPrevMonth,
          onNext: onNextMonth,
        ),
        SizedBox(height: 10.h),
        const _WeekHeader(),
        SizedBox(height: 8.h),
        _CalendarGrid(
          grid: grid,
          focusedMonth: focusedMonth,
          selectedDay: selectedDay,
          byDay: byDay,
          currencySymbol: currencySymbol,
          onTap: (d) => onDayTap(d, docsForDayAll(docs, d)),
        ),
        SizedBox(height: 12.h),
      ],
    );
  }
}

class _QuarterlySection extends StatelessWidget {
  const _QuarterlySection({
    required this.year,
    required this.docs,
    required this.currencySymbol,
    required this.onPrevYear,
    required this.onNextYear,
    required this.onExportAll,
  });

  final int year;
  final List<DocModelIM> docs;
  final String currencySymbol;

  final VoidCallback onPrevYear;
  final VoidCallback onNextYear;
  final VoidCallback onExportAll;

  @override
  Widget build(BuildContext context) {
    bool isInvOrEst(DocModelIM d) =>
        d.type == DocTypeIM.invoice || d.type == DocTypeIM.estimate;

    double sumTotal(List<DocModelIM> list) {
      return list.fold<double>(0, (sum, d) => sum + DocCalculatorIM.total(d));
    }

    final yearDocs = docs
        .where((d) => d.issued.year == year && isInvOrEst(d))
        .toList();
    final yearTotal = sumTotal(yearDocs);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(title: '$year', onPrev: onPrevYear, onNext: onNextYear),
        SizedBox(height: 16.h),
        _FlatMoneyRowIM(
          label: 'Total',
          amount: yearTotal,
          currency: currencySymbol,
          amountBold: true,
          radius: 12.r,
        ),
        SizedBox(height: 16.h),
        ...List.generate(4, (i) {
          final q = 4 - i;
          final startMonth = 1 + (q - 1) * 3;
          final months = [startMonth, startMonth + 1, startMonth + 2];

          final qDocs = docs.where((d) {
            final m = d.issued.month;
            return d.issued.year == year &&
                m >= startMonth &&
                m <= startMonth + 2 &&
                isInvOrEst(d);
          }).toList();
          final qTotal = sumTotal(qDocs);

          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: _QuarterFlatCardIM(
              quarter: 'Q$q',
              total: qTotal,
              currency: currencySymbol,
              initiallyExpanded: q == 4,
              monthRows: months.map((m) {
                final mDocs = docs.where((d) {
                  return d.issued.year == year &&
                      d.issued.month == m &&
                      isInvOrEst(d);
                }).toList();
                final mTotal = sumTotal(mDocs);

                final label = DateFormat('MMMM').format(DateTime(year, m, 1));

                return _FlatMoneyRowIM(
                  label: label,
                  amount: mTotal,
                  currency: currencySymbol,
                  amountBold: false,
                  radius: 0,
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.onPrev,
    required this.onNext,
  });

  final String title;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: const Color(0xFF191D23),
              fontSize: isTablet ? 32 : 32.sp,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
        ),
        IconButton(
          onPressed: onPrev,
          icon: Icon(Icons.chevron_left_rounded, size: isTablet ? 26 : 26.sp),
        ),
        IconButton(
          onPressed: onNext,
          icon: Icon(Icons.chevron_right_rounded, size: isTablet ? 26 : 26.sp),
        ),
      ],
    );
  }
}

class _WeekHeader extends StatelessWidget {
  const _WeekHeader();

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Row(
      children: labels
          .map(
            (t) => Expanded(
              child: Center(
                child: Text(
                  t,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFFA1A7BA),
                    fontSize: isTablet ? 12 : 12.sp,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                    height: 1.33,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.grid,
    required this.focusedMonth,
    required this.selectedDay,
    required this.byDay,
    required this.onTap,
    required this.currencySymbol,
  });

  final List<DateTime> grid;
  final DateTime focusedMonth;
  final DateTime? selectedDay;
  final Map<DateTime, List<DocModelIM>> byDay;
  final ValueChanged<DateTime> onTap;
  final String currencySymbol;

  bool _inMonth(DateTime d) =>
      d.month == focusedMonth.month && d.year == focusedMonth.year;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final border = const Color(0xFFEBF0FF);

    final weeks = <List<DateTime>>[];
    for (var i = 0; i < grid.length; i += 7) {
      weeks.add(grid.sublist(i, i + 7));
    }
    while (weeks.isNotEmpty && weeks.last.every((d) => !_inMonth(d))) {
      weeks.removeLast();
    }

    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;

        final cellH = (w / 7) * 0.95;
        final cellHeight = cellH.clamp(62.0, 96.0);

        final vPad = isTablet ? 4.0 : 4.h;
        final hPad = isTablet ? 6.0 : 6.w;
        final dotSize = isTablet ? 4.0 : 4.r;
        final countFont = isTablet ? 12.0 : 12.sp;
        final dayFont = isTablet ? 12.0 : 12.sp;

        return ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: Column(
            children: List.generate(weeks.length, (row) {
              final week = weeks[row];

              return Row(
                children: week.map((d) {
                  final inMonth = _inMonth(d);
                  final isSelected =
                      selectedDay != null && isSameDay(d, selectedDay!);

                  final dayDocs = byDay[ymd(d)] ?? const <DocModelIM>[];

                  final invCount = dayDocs
                      .where((x) => x.type == DocTypeIM.invoice)
                      .length;
                  final estCount = dayDocs
                      .where((x) => x.type == DocTypeIM.estimate)
                      .length;

                  final hasInv = invCount > 0;
                  final hasEst = estCount > 0;

                  final bg = inMonth
                      ? const Color(0xFFF9F8F8)
                      : Colors.transparent;

                  final numberColor = inMonth
                      ? const Color(0xFF191D23)
                      : const Color(0xFFA1A7BA);

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(d),
                      child: Container(
                        height: cellHeight,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF4775FF).withOpacity(0.10)
                              : bg,
                          border: Border(
                            right: BorderSide(color: border, width: 1),
                            bottom: BorderSide(color: border, width: 1),
                            left: BorderSide(
                              color: (week.first == d)
                                  ? border
                                  : Colors.transparent,
                              width: 1,
                            ),
                            top: BorderSide(
                              color: (row == 0) ? border : Colors.transparent,
                              width: 1,
                            ),
                          ),
                        ),
                        padding: EdgeInsets.symmetric(vertical: vPad),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: hPad),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${d.day}',
                                    style: TextStyle(
                                      color: isSelected
                                          ? const Color(0xFF4775FF)
                                          : numberColor,
                                      fontSize: dayFont,
                                      fontFamily: 'Roboto',
                                      fontWeight: FontWeight.w500,
                                      height: 1.33,
                                    ),
                                  ),
                                  if (hasInv || hasEst) ...[
                                    SizedBox(width: isTablet ? 4 : 4.w),
                                    if (hasInv)
                                      Container(
                                        width: dotSize,
                                        height: dotSize,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF4775FF),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    if (hasInv && hasEst)
                                      SizedBox(width: isTablet ? 3 : 3.w),
                                    if (hasEst)
                                      Container(
                                        width: dotSize,
                                        height: dotSize,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFF00A55F),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                right: hPad,
                                bottom: isTablet ? 2 : 2.h,
                              ),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: (inMonth && (hasInv || hasEst))
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          if (hasInv)
                                            Text(
                                              '$invCount',
                                              style: TextStyle(
                                                color: const Color(0xFF4775FF),
                                                fontSize: countFont,
                                                fontFamily: 'Roboto',
                                                fontWeight: FontWeight.w700,
                                                height: 1.33,
                                              ),
                                            ),
                                          if (hasInv && hasEst)
                                            SizedBox(
                                              width: isTablet ? 10 : 10.w,
                                            ),
                                          if (hasEst)
                                            Text(
                                              '$estCount',
                                              style: TextStyle(
                                                color: const Color(0xFF00A55F),
                                                fontSize: countFont,
                                                fontFamily: 'Roboto',
                                                fontWeight: FontWeight.w700,
                                                height: 1.33,
                                              ),
                                            ),
                                        ],
                                      )
                                    : SizedBox(height: isTablet ? 14 : 14.h),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        );
      },
    );
  }
}

class _TotalRowIM extends StatelessWidget {
  const _TotalRowIM({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: const Color(0xFF191D23),
              fontSize: isTablet ? 16 : 16.sp,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w400,
              height: 1.50,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: const Color(0xFF191D23),
            fontSize: isTablet ? 16 : 16.sp,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w400,
            height: 1.50,
          ),
        ),
      ],
    );
  }
}

class _FlatMoneyRowIM extends StatelessWidget {
  const _FlatMoneyRowIM({
    required this.label,
    required this.amount,
    required this.currency,
    required this.amountBold,
    required this.radius,
    this.withTopBorder = false,
    this.withBottomBorder = false,
  });

  final String label;
  final double amount;
  final String currency;
  final bool amountBold;
  final double radius;
  final bool withTopBorder;
  final bool withBottomBorder;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final borderColor = const Color(0xFFEBF0FF);

    final labelSize = isTablet ? 14.0 : 14.sp;
    final valueSize = isTablet ? 16.0 : 16.sp;

    return Container(
      height: isTablet ? 44 : 44.h,
      padding: EdgeInsets.only(
        top: isTablet ? 10 : 10.h,
        bottom: isTablet ? 10 : 10.h,
        left: isTablet ? 12 : 12.w,
        right: isTablet ? 10 : 10.w,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F8),
        borderRadius: BorderRadius.circular(radius),
        border: (withTopBorder || withBottomBorder)
            ? Border(
                top: withTopBorder
                    ? BorderSide(color: borderColor, width: 1)
                    : BorderSide.none,
                bottom: withBottomBorder
                    ? BorderSide(color: borderColor, width: 1)
                    : BorderSide.none,
              )
            : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.black,
                fontSize: labelSize,
                fontFamily: 'Roboto',
                fontWeight: FontWeight.w400,
                height: 1.43,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                amount.toStringAsFixed(2),
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: valueSize,
                  fontFamily: 'Roboto',
                  fontWeight: amountBold ? FontWeight.w600 : FontWeight.w400,
                  height: 1.50,
                ),
              ),
              SizedBox(width: isTablet ? 2 : 2.w),
              Text(
                currency,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: const Color(0xFFA1A7BA),
                  fontSize: valueSize,
                  fontFamily: 'Roboto',
                  fontWeight: amountBold ? FontWeight.w600 : FontWeight.w400,
                  height: 1.50,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuarterFlatCardIM extends StatefulWidget {
  const _QuarterFlatCardIM({
    required this.quarter,
    required this.total,
    required this.currency,
    required this.monthRows,
    required this.initiallyExpanded,
  });

  final String quarter;
  final double total;
  final String currency;
  final List<Widget> monthRows;
  final bool initiallyExpanded;

  @override
  State<_QuarterFlatCardIM> createState() => _QuarterFlatCardIMState();
}

class _QuarterFlatCardIMState extends State<_QuarterFlatCardIM> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        color: const Color(0xFFF9F8F8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: _FlatMoneyRowIM(
                label: widget.quarter,
                amount: widget.total,
                currency: widget.currency,
                amountBold: true,
                radius: 0,
                withBottomBorder: _expanded,
              ),
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Column(
                children: [
                  ...widget.monthRows,
                  SizedBox(height: 20.h),
                ],
              ),
              crossFadeState: _expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 180),
            ),
          ],
        ),
      ),
    );
  }
}
