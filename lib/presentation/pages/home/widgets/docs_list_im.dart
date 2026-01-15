import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_status_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';

class DocsListIM extends StatelessWidget {
  final List<DocModelIM> docs;
  final List<ClientModelIM> clients;
  final DocTypeIM type;
  final String currencySymbol;
  final void Function(DocModelIM) onOpen;
  final void Function(DocModelIM) onDelete;
  final void Function(DocModelIM) onToggleStatus;

  const DocsListIM({
    super.key,
    required this.docs,
    required this.clients,
    required this.type,
    required this.currencySymbol,
    required this.onOpen,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final radius = isTablet ? 20.r : 20.r;

    return ListView.separated(
      padding: EdgeInsets.only(bottom: isTablet ? 24 : 24.h),
      itemCount: docs.length,
      separatorBuilder: (_, __) => SizedBox(height: isTablet ? 8 : 8.h),
      itemBuilder: (_, i) {
        final d = docs[i];
        final total = DocCalculatorIM.total(d);
        final client = clients
            .where((c) => c.id == d.clientId)
            .cast<ClientModelIM?>()
            .firstOrNull;

        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Slidable(
            key: Key(d.id),

            startActionPane: ActionPane(
              motion: const ScrollMotion(),
              children: [
                SlidableAction(
                  onPressed: (_) => onToggleStatus(d),
                  backgroundColor: AppColorsIM.accentThird,
                  foregroundColor: Colors.white,
                  icon: Icons.check_circle_outline,
                  label: 'Status',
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

            child: Container(
              padding: EdgeInsets.fromLTRB(
                isTablet ? 12 : 12.w,
                isTablet ? 12 : 12.h,
                isTablet ? 12 : 12.w,
                isTablet ? 12 : 12.h,
              ),
              decoration: BoxDecoration(
                color: AppColorsIM.tertiaryTertiaryThird,
              ),
              child: InkWell(
                onTap: () => onOpen(d),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            client?.name.trim().isNotEmpty == true
                                ? client!.name
                                : 'No client',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColorsIM.textPrimary,
                              fontSize: isTablet ? 16 : 16.sp,
                              fontFamily: 'Roboto',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: isTablet ? 4 : 4.h),
                          Text(
                            '#${d.number}  •  ${_fmtDate(d.issued)}',
                            style: TextStyle(
                              color: AppColorsIM.textSecondary,
                              fontSize: isTablet ? 12 : 12.sp,
                              fontFamily: 'Roboto',
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: isTablet ? 8 : 8.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _StatusLabelIM(d.status),
                        SizedBox(height: isTablet ? 8 : 8.h),
                        Text(
                          '$currencySymbol${total.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppColorsIM.textPrimary,
                            fontSize: isTablet ? 14 : 14.sp,
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _fmtDate(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final mon = d.month.toString().padLeft(2, '0');
    final year = d.year;
    return '$day.$mon.$year';
  }
}

class _StatusLabelIM extends StatelessWidget {
  final DocStatusIM status;
  const _StatusLabelIM(this.status);

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    String text;
    Color color;

    switch (status) {
      case DocStatusIM.paid:
        text = 'Paid';
        color = AppColorsIM.accentThird;
        break;
      case DocStatusIM.unpaid:
        text = 'Unpaid';
        color = AppColorsIM.accentSecondary;
        break;
      case DocStatusIM.pending:
        text = 'Pending';
        color = AppColorsIM.accentSecondary;
        break;
    }

    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: isTablet ? 12 : 12.sp,
        fontFamily: 'Roboto',
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
