import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';
import 'package:lottie/lottie.dart';

class EmptyDataStateIM extends StatelessWidget {
  final DocTypeIM? type;
  final bool isClient;
  final bool isSearch;
  final String lottiePath;

  const EmptyDataStateIM({
    super.key,
    this.type,
    this.isClient = false,
    this.isSearch = false,
    this.lottiePath = 'assets/lottie/empty_docs.json',
  });

  @override
  Widget build(BuildContext context) {
    final title = isClient
        ? 'Add Client'
        : isSearch
        ? 'No results'
        : (type == DocTypeIM.invoice ? 'No invoices yet' : 'No estimates yet');

    final subtitle = isClient
        ? 'You haven’t added any clients yet.\nTap the button below to add your first one.'
        : isSearch
        ? 'We couldn’t find anything matching your search.'
        : (type == DocTypeIM.invoice
              ? "You haven't created any invoices yet.\nTap the button below to create your first one."
              : "You haven't created any estimates yet.\nTap the button below to create your first one.");

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(lottiePath, width: 145.w, height: 100.w, repeat: false),
          4.verticalSpace,
          Text(title, style: AppTypographyIM.bodyL),
          4.verticalSpace,
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
          ),
        ],
      ),
    );
  }
}
