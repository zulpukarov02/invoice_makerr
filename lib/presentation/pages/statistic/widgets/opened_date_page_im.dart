import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_status_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_state_im.dart';

import 'stats_helpers_im.dart';

import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class OpenedDatePageIM extends StatelessWidget {
  const OpenedDatePageIM({
    super.key,
    required this.date,
    required this.docs,
    required this.currencySymbol,
    required this.clientNameById,
    required this.onOpenDoc,
    required this.onDelete,
    required this.onEdit,
  });

  final DateTime date;
  final List<DocModelIM> docs;
  final String currencySymbol;
  final Map<String, String> clientNameById;
  final void Function(DocModelIM) onOpenDoc;
  final void Function(DocModelIM) onDelete;
  final void Function(DocModelIM) onEdit;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final r16 = isTablet ? 16.0 : 16.r;

    return BlocBuilder<DocsCubitIM, DocsStateIM>(
      builder: (context, state) {
        final currentDocs = state.docs.where((d) {
          return d.issued.year == date.year &&
              d.issued.month == date.month &&
              d.issued.day == date.day;
        }).toList();

        return Scaffold(
          body: CupertinoPageScaffold(
            backgroundColor: Colors.white,
            navigationBar: CupertinoNavigationBar(
              backgroundColor: Colors.white,
              automaticallyImplyLeading: false,
              leading: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(context).pop(),
                child: Icon(
                  CupertinoIcons.back,
                  size: isTablet ? 26 : 26.sp,
                  color: Colors.black,
                ),
              ),
              middle: Text(dayTitle(date)),
            ),
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isTablet ? 760 : 620),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      isTablet ? 16 : 16.w,
                      isTablet ? 12 : 12.h,
                      isTablet ? 16 : 16.w,
                      isTablet ? 24 : 24.h,
                    ),
                    children: [
                      SizedBox(height: isTablet ? 12 : 12.h),

                      if (currentDocs.isEmpty)
                        const _EmptyCardIM()
                      else
                        ...currentDocs.map((d) {
                          final clientName = (d.clientId != null)
                              ? (clientNameById[d.clientId!] ?? 'Client')
                              : 'Client';

                          return Padding(
                            padding: EdgeInsets.only(bottom: 12.h),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(r16),
                              child: Slidable(
                                key: Key(d.id),

                                startActionPane: ActionPane(
                                  motion: const ScrollMotion(),
                                  children: [
                                    SlidableAction(
                                      onPressed: (_) => onEdit(d),
                                      backgroundColor:
                                          AppColorsIM.accentPrimary,
                                      foregroundColor: Colors.white,
                                      icon: Icons.edit,
                                      label: 'Edit',
                                    ),
                                  ],
                                ),

                                endActionPane: ActionPane(
                                  motion: const ScrollMotion(),
                                  children: [
                                    SlidableAction(
                                      onPressed: (_) => onDelete(d),
                                      backgroundColor: AppColorsIM.systemOne,
                                      foregroundColor: Colors.white,
                                      icon: Icons.delete_outline,
                                      label: 'Delete',
                                    ),
                                  ],
                                ),

                                child: _DocCardIM(
                                  doc: d,
                                  currencySymbol: currencySymbol,
                                  clientName: clientName,
                                  onTap: () => onOpenDoc(d),
                                ),
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyCardIM extends StatelessWidget {
  const _EmptyCardIM();

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return Container(
      padding: EdgeInsets.all(isTablet ? 18 : 18.r),
      decoration: BoxDecoration(
        color: AppColorsIM.mainBackgroundOne,
        borderRadius: BorderRadius.circular(isTablet ? 16 : 16.r),
        boxShadow: const [BoxShadow(blurRadius: 14, color: Color(0x14000000))],
      ),
      child: Text(
        'No invoices for this day.',
        style: AppTypographyIM.bodyM
            .c(AppColorsIM.textPrimary)
            .s(isTablet ? 14 : 14.sp),
      ),
    );
  }
}

class _DocCardIM extends StatelessWidget {
  const _DocCardIM({
    required this.doc,
    required this.currencySymbol,
    required this.clientName,
    required this.onTap,
  });

  final DocModelIM doc;
  final String currencySymbol;
  final String clientName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    final padTop = isTablet ? 12.0 : 12.h;
    final padLeft = isTablet ? 12.0 : 12.w;
    final padRight = isTablet ? 6.0 : 6.w;
    final padBottom = isTablet ? 16.0 : 16.h;

    final gap4 = isTablet ? 4.0 : 4.h;
    final gap8w = isTablet ? 8.0 : 8.w;
    final gap16w = isTablet ? 16.0 : 16.w;

    final dot = isTablet ? 4.0 : 4.r;

    final titleFs = isTablet ? 16.0 : 16.sp;
    final subFs = isTablet ? 14.0 : 14.sp;
    final moneyFs = isTablet ? 16.0 : 16.sp;

    final rightMinW = isTablet ? 140.0 : 117.w;
    final rightMaxW = isTablet ? 180.0 : 140.w;

    final totalText = money(invoiceTotal(doc), symbol: currencySymbol);
    final dateText = DateFormat('d MMM yyyy').format(doc.issued);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          top: padTop,
          left: padLeft,
          right: padRight,
          bottom: padBottom,
        ),

        decoration: const BoxDecoration(color: Color(0xFFF9F8F8)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clientName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: titleFs,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w600,
                      height: 1.50,
                    ),
                  ),
                  SizedBox(height: gap4),
                  Row(
                    children: [
                      Text(
                        '#${doc.number}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFFA1A7BA),
                          fontSize: subFs,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w400,
                          height: 1.43,
                        ),
                      ),
                      SizedBox(width: gap8w),
                      Container(
                        width: dot,
                        height: dot,
                        decoration: const BoxDecoration(
                          color: Color(0xFFA1A7BA),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: gap8w),
                      Expanded(
                        child: Text(
                          dateText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFA1A7BA),
                            fontSize: subFs,
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w400,
                            height: 1.43,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(width: gap16w),

            ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: rightMinW,
                maxWidth: rightMaxW,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _pillFor(context, doc.status),
                  SizedBox(height: gap4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        totalText,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: moneyFs,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w600,
                          height: 1.50,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillFor(BuildContext context, DocStatusIM st) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    late final String text;
    late final Color fg;

    switch (st) {
      case DocStatusIM.paid:
        text = 'Paid';
        fg = const Color(0xFF00A55F);
        break;
      case DocStatusIM.unpaid:
        text = 'Unpaid';
        fg = const Color(0xFFFFB600);
        break;
      case DocStatusIM.pending:
        text = 'Pending';
        fg = const Color(0xFFFFB600);
        break;
    }

    final pxH = isTablet ? 8.0 : 8.w;
    final pxV = isTablet ? 2.0 : 2.h;
    final r = isTablet ? 100.0 : 100.r;
    final fs = isTablet ? 12.0 : 12.sp;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: pxH, vertical: pxV),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(r)),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: fg,
          fontSize: fs,
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w400,
          height: 1.33,
        ),
      ),
    );
  }
}
