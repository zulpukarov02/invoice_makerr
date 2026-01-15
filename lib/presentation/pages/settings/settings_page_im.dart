import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/settings/widgets/business_info_page_im.dart';
import 'package:invoice_maker/presentation/pages/settings/widgets/currency_page_im.dart';
import 'package:invoice_maker/presentation/pages/settings/widgets/install_date_service_im.dart';
import 'package:invoice_maker/presentation/pages/statistic/widgets/invoice_export_service_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_state_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_state_im.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _boxName = 'settings';

  @override
  Widget build(BuildContext context) {
    final box = Hive.box(_boxName);

    return Scaffold(
      backgroundColor: AppColorsIM.mainBackgroundOne,
      appBar: AppBar(
        backgroundColor: AppColorsIM.mainBackgroundOne,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new, size: 20.sp),
          color: AppColorsIM.textPrimary,
        ),
        centerTitle: true,
        title: Text(
          'Settings',
          style: TextStyle(
            fontFamily: 'Roboto',
            fontSize: 18.sp,
            fontWeight: FontWeight.w500,
            height: 1.56,
            color: AppColorsIM.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<SettingsCubitIM, SettingsStateIM>(
          builder: (context, state) {
            final businessName = state.profile.name.trim().isEmpty
                ? 'Business name'
                : state.profile.name.trim();

            final currencyCode = state.currencyCode.trim();
            final currencySymbol = state.currencySymbol.trim();

            return BlocBuilder<DocsCubitIM, DocsStateIM>(
              builder: (context, docsState) {
                final docs = docsState.docs;

                final invoiceCount = docs
                    .where((d) => d.type == DocTypeIM.invoice)
                    .length;
                final estimateCount = docs
                    .where((d) => d.type == DocTypeIM.estimate)
                    .length;

                final installedAt = InstallDateServiceIM.getOrCreate(box);
                final sinceText = DateFormat('dd.MM.yyyy').format(installedAt);

                return ListView(
                  padding: EdgeInsets.all(16.w),
                  children: [
                    _HeaderCardIM(
                      businessName: businessName,
                      invoiceCount: invoiceCount,
                      estimateCount: estimateCount,
                      sinceText: sinceText,
                      box: box,
                    ),
                    SizedBox(height: 24.h),

                    _sectionTitle('Account info'),
                    SizedBox(height: 8.h),
                    _SettingsTileIM(
                      title: 'My profile',
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BusinessInfoPageIM(),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 8.h),
                    Builder(
                      builder: (buttonContext) {
                        return _SettingsTileIM(
                          title: 'Download data',
                          onTap: () async {
                            final docs = context.read<DocsCubitIM>().state.docs;

                            final hasInvoices = docs.any(
                              (d) => d.type == DocTypeIM.invoice,
                            );

                            if (!hasInvoices) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'No invoices found to download',
                                  ),
                                ),
                              );
                              return;
                            }

                            Rect? shareOrigin;
                            final box =
                                buttonContext.findRenderObject() as RenderBox?;
                            if (box != null) {
                              final position = box.localToGlobal(Offset.zero);
                              shareOrigin = position & box.size;
                            }

                            try {
                              final clients = context
                                  .read<ClientsCubitIM>()
                                  .state
                                  .clients;
                              final currencySymbol = context
                                  .read<SettingsCubitIM>()
                                  .state
                                  .currencySymbol;

                              final clientNameById = <String, String>{
                                for (final c in clients)
                                  c.id: (c.name.trim().isEmpty
                                      ? 'Client'
                                      : c.name.trim()),
                              };

                              await InvoiceExportServiceIM.shareInvoicesCsv(
                                docs: docs,
                                clientNameById: clientNameById,
                                currencySymbol: currencySymbol,
                                sharePositionOrigin: shareOrigin,
                              );
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Failed to download data. Please try again.',
                                  ),
                                ),
                              );
                              debugPrint('Export error: $e');
                            }
                          },
                        );
                      },
                    ),

                    SizedBox(height: 8.h),
                    _SettingsTileIM(
                      title: 'Currency',
                      subtitle: '$currencySymbol  $currencyCode',
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CurrencyPageIM(),
                          ),
                        );
                      },
                    ),

                    SizedBox(height: 24.h),

                    _sectionTitle('Settings'),
                    SizedBox(height: 8.h),
                    _SettingsTileIM(
                      title: 'Privacy Policy',
                      onTap: () => _openUrl('https://www.google.com/', context),
                    ),
                    SizedBox(height: 8.h),
                    _SettingsTileIM(
                      title: 'Terms & Use',
                      onTap: () => _openUrl('https://www.google.com/', context),
                    ),
                    SizedBox(height: 8.h),
                    _SettingsTileIM(
                      title: 'Contact Us',
                      onTap: () => _openUrl('https://www.google.com/', context),
                    ),

                    SizedBox(height: 24.h),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _openUrl(String url, BuildContext context) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not launch URL')));
    }
  }

  static Widget _sectionTitle(String text) => Text(
    text,
    style: TextStyle(
      fontFamily: 'Roboto',
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      height: 1.33,
      color: AppColorsIM.textSecondary,
    ),
  );
}

class _HeaderCardIM extends StatelessWidget {
  final String businessName;
  final int invoiceCount;
  final int estimateCount;
  final String sinceText;

  final Box box;

  static const String _logoKey = 'business_logo';

  const _HeaderCardIM({
    required this.businessName,
    required this.invoiceCount,
    required this.estimateCount,
    required this.sinceText,
    required this.box,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ValueListenableBuilder(
          valueListenable: box.listenable(keys: const [_logoKey]),
          builder: (context, _, __) {
            final bytes = box.get(_logoKey);
            final hasBytes = bytes is Uint8List && bytes.isNotEmpty;

            return Container(
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                color: AppColorsIM.tertiaryTertiaryTwo,
                borderRadius: BorderRadius.circular(88.r),
              ),
              clipBehavior: Clip.antiAlias,
              child: hasBytes
                  ? Image.memory(bytes, fit: BoxFit.cover)
                  : Icon(
                      Icons.person_rounded,
                      size: 48.sp,
                      color: AppColorsIM.textSecondary,
                    ),
            );
          },
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: 2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  businessName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 24.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.33,
                    color: AppColorsIM.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Total $invoiceCount invoices / $estimateCount estimates',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                    color: AppColorsIM.textPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Since $sinceText',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.33,
                    color: AppColorsIM.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsTileIM extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SettingsTileIM({required this.title, this.subtitle, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorsIM.tertiaryTertiaryThird,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.50,
                        color: AppColorsIM.textPrimary,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w400,
                          height: 1.33,
                          color: AppColorsIM.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 24.sp,
                color: AppColorsIM.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
