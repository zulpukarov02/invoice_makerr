import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_status_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';

typedef DocPreviewBuilderIM =
    Widget Function(BuildContext context, DocModelIM doc);

DateTime ymd(DateTime d) => DateTime(d.year, d.month, d.day);

extension DocStatsXIM on DocModelIM {
  bool get isInvoice => type == DocTypeIM.invoice;
  bool get isPaid => status == DocStatusIM.paid;
}

int quarterOfMonth(int month) => ((month - 1) ~/ 3) + 1;

String monthTitle(DateTime d) => DateFormat('MMMM').format(d);
String dayTitle(DateTime d) => DateFormat('d MMM yyyy').format(d);

String money(double v, {required String symbol}) =>
    '$symbol${v.toStringAsFixed(2)}';

double sumPaid(Iterable<DocModelIM> docs) => docs
    .where((d) => d.isInvoice && d.isPaid)
    .fold(0.0, (s, d) => s + DocCalculatorIM.total(d));

double invoiceTotal(DocModelIM d) => DocCalculatorIM.total(d);

Map<DateTime, List<DocModelIM>> groupInvoicesByDay(List<DocModelIM> all) {
  final map = <DateTime, List<DocModelIM>>{};
  for (final d in all.where((x) => x.isInvoice)) {
    final key = ymd(d.issued);
    map.putIfAbsent(key, () => []).add(d);
  }
  for (final e in map.entries) {
    e.value.sort((a, b) => b.issued.compareTo(a.issued));
  }
  return map;
}

DocStatusIM? statusForDay(List<DocModelIM> docs) {
  if (docs.any((d) => d.status == DocStatusIM.unpaid)) {
    return DocStatusIM.unpaid;
  }
  if (docs.any((d) => d.status == DocStatusIM.pending)) {
    return DocStatusIM.pending;
  }
  if (docs.any((d) => d.status == DocStatusIM.paid)) return DocStatusIM.paid;
  return null;
}

Color statusColor(DocStatusIM s) {
  switch (s) {
    case DocStatusIM.paid:
      return const Color(0xFF00A55F);
    case DocStatusIM.unpaid:
      return const Color(0xFFFF383C);
    case DocStatusIM.pending:
      return const Color(0xFF4775FF);
  }
}

List<DateTime> buildMonthGrid(DateTime focusedMonth) {
  final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
  final offset = firstOfMonth.weekday % 7;
  final gridStart = firstOfMonth.subtract(Duration(days: offset));
  return List.generate(42, (i) => ymd(gridStart.add(Duration(days: i))));
}

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

DateTime addMonths(DateTime d, int delta) =>
    DateTime(d.year, d.month + delta, 1);

List<DocModelIM> invoicesForMonth(List<DocModelIM> all, DateTime month) => all
    .where(
      (d) =>
          d.isInvoice &&
          d.issued.year == month.year &&
          d.issued.month == month.month,
    )
    .toList();

List<DocModelIM> invoicesForDay(List<DocModelIM> all, DateTime day) {
  final k = ymd(day);
  return all.where((d) => d.isInvoice && isSameDay(ymd(d.issued), k)).toList();
}

List<DocModelIM> invoicesForYear(List<DocModelIM> all, int year) =>
    all.where((d) => d.isInvoice && d.issued.year == year).toList();

List<DocModelIM> invoicesForQuarter(List<DocModelIM> all, int year, int q) =>
    all.where((d) {
      if (!d.isInvoice) return false;
      if (d.issued.year != year) return false;
      return quarterOfMonth(d.issued.month) == q;
    }).toList();

List<DocModelIM> invoicesForMonthInYear(
  List<DocModelIM> all,
  int year,
  int month,
) => all
    .where(
      (d) => d.isInvoice && d.issued.year == year && d.issued.month == month,
    )
    .toList();

int invoicesCount(Iterable<DocModelIM> docs) =>
    docs.where((d) => d.type == DocTypeIM.invoice).length;

int estimatesCount(Iterable<DocModelIM> docs) =>
    docs.where((d) => d.type == DocTypeIM.estimate).length;

double sumMonthTotalAllDocs(List<DocModelIM> all, DateTime month) => all
    .where((d) => d.issued.year == month.year && d.issued.month == month.month)
    .fold(0.0, (s, d) => s + DocCalculatorIM.total(d));

Map<DateTime, List<DocModelIM>> groupDocsByDayAll(List<DocModelIM> all) {
  final map = <DateTime, List<DocModelIM>>{};
  for (final d in all) {
    final key = ymd(d.issued);
    map.putIfAbsent(key, () => []).add(d);
  }
  for (final e in map.entries) {
    e.value.sort((a, b) => b.issued.compareTo(a.issued));
  }
  return map;
}

List<DocModelIM> docsForDayAll(List<DocModelIM> all, DateTime day) {
  final k = ymd(day);
  return all.where((d) => isSameDay(ymd(d.issued), k)).toList();
}
