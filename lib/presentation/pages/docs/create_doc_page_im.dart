import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'package:invoice_maker/data/docs/models/doc_item_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/data/docs/models/money_value_im.dart';
import 'package:invoice_maker/presentation/components/fields_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_state_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/docs/preview_doc_page_im.dart';
import 'package:invoice_maker/presentation/pages/docs/widgets/add_item_sheet_im.dart';
import 'package:invoice_maker/presentation/pages/docs/widgets/date_picker_im.dart';
import 'package:invoice_maker/presentation/pages/docs/widgets/money_value_sheet_im.dart';
import 'package:invoice_maker/presentation/pages/docs/widgets/select_client_sheet_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

class CreateDocPageIM extends StatefulWidget {
  final DocTypeIM type;
  final DocModelIM? docToEdit;

  const CreateDocPageIM({super.key, required this.type, this.docToEdit});

  @override
  State<CreateDocPageIM> createState() => _CreateDocPageIMState();
}

class _CreateDocPageIMState extends State<CreateDocPageIM> {
  late DocModelIM _doc;
  late final TextEditingController _numberC;
  final _fmt = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();

    if (widget.docToEdit != null) {
      _doc = widget.docToEdit!;
    } else {
      final allDocs = context.read<DocsCubitIM>().state.docs;
      final nextNumber = _generateNextNumber(allDocs, widget.type);
      _doc = DocModelIM.empty(widget.type).copyWith(number: nextNumber);
    }

    _numberC = TextEditingController(text: _doc.number)
      ..addListener(() {
        setState(() {
          _doc = _doc.copyWith(number: _numberC.text.trim());
        });
      });
  }

  String _generateNextNumber(List<DocModelIM> docs, DocTypeIM type) {
    final sameTypeDocs = docs.where((d) => d.type == type).toList();
    if (sameTypeDocs.isEmpty) return '001';
    int maxNum = 0;
    for (var doc in sameTypeDocs) {
      final numVal = int.tryParse(doc.number) ?? 0;
      if (numVal > maxNum) maxNum = numVal;
    }
    return (maxNum + 1).toString().padLeft(3, '0');
  }

  @override
  void dispose() {
    _numberC.dispose();
    super.dispose();
  }

  Future<void> _pickIssued() async {
    final d = await showDatePickerIM(
      context: context,
      initialDate: _doc.issued,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    final due = _doc.due.isBefore(d) ? d : _doc.due;
    setState(() => _doc = _doc.copyWith(issued: d, due: due));
  }

  Future<void> _pickDue() async {
    final d = await showDatePickerIM(
      context: context,
      initialDate: _doc.due,
      firstDate: _doc.issued,
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() => _doc = _doc.copyWith(due: d));
  }

  Future<void> _openSelectClient() async {
    final id = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      constraints: const BoxConstraints(maxWidth: double.infinity),
      builder: (sheetCtx) => FractionallySizedBox(
        widthFactor: 1,
        child: const SelectClientSheetIM(),
      ),
    );

    if (id == null) return;
    setState(() => _doc = _doc.copyWith(clientId: id));
  }

  Future<void> _addItem() async {
    final item = await showCupertinoModalBottomSheet<DocItemIM>(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      topRadius: Radius.circular(28.r),
      builder: (_) => const AddItemSheetIM(),
    );
    if (item == null) return;
    setState(() => _doc = _doc.copyWith(items: [..._doc.items, item]));
  }

  Future<void> _openDiscount() async {
    final v = await showCupertinoModalBottomSheet<MoneyValueIM>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      expand: false,
      topRadius: Radius.circular(28.r),
      builder: (_) => MoneyValueSheetIM(
        mode: MoneySheetModeIM.discount,
        initial: _doc.discount,
      ),
    );
    if (v == null) return;
    setState(() => _doc = _doc.copyWith(discount: v));
  }

  Future<void> _openTax() async {
    final v = await showCupertinoModalBottomSheet<MoneyValueIM>(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      topRadius: Radius.circular(28.r),
      builder: (_) =>
          MoneyValueSheetIM(mode: MoneySheetModeIM.tax, initial: _doc.tax),
    );
    if (v == null) return;
    setState(() => _doc = _doc.copyWith(tax: v));
  }

  Future<void> _openShipping() async {
    final v = await showCupertinoModalBottomSheet<MoneyValueIM>(
      context: context,
      backgroundColor: Colors.transparent,
      expand: false,
      topRadius: Radius.circular(28.r),
      builder: (_) => MoneyValueSheetIM(
        mode: MoneySheetModeIM.shipping,
        initial: _doc.shipping,
      ),
    );
    if (v == null) return;
    setState(() => _doc = _doc.copyWith(shipping: v));
  }

  Future<void> _saveAndBack() async {
    FocusScope.of(context).unfocus();

    if (_doc.clientId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select a client')));
      return;
    }
    if (_doc.items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Add at least one item')));
      return;
    }

    await Future.delayed(const Duration(milliseconds: 150));

    final nowIso = DateTime.now().toIso8601String();
    final toSave = _doc.copyWith(
      number: _numberC.text.trim(),
      updatedAtIso: nowIso,
    );

    try {
      await context.read<DocsCubitIM>().upsert(toSave);

      if (!mounted) return;
      Navigator.pop(context, toSave);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final double iconSize = isTablet ? 28.0 : 24.0;
    final double backIconSize = isTablet ? 24.0 : 20.0;
    const btnConstraints = BoxConstraints(minWidth: 44, minHeight: 44);
    final isInvoice = widget.type == DocTypeIM.invoice;
    final currencySymbol = context.select(
      (SettingsCubitIM c) => c.state.currencySymbol,
    );
    final currencyCode = context.select(
      (SettingsCubitIM c) => c.state.currencyCode,
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColorsIM.mainBackgroundOne,
        appBar: AppBar(
          backgroundColor: AppColorsIM.mainBackgroundOne,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            constraints: btnConstraints,
            padding: EdgeInsets.zero,
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: backIconSize,
              color: AppColorsIM.textPrimary,
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 8),
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () async {
                FocusScope.of(context).unfocus();
                final updated = await Navigator.push<DocModelIM>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PreviewDocPageIM(doc: _doc, isNew: true),
                  ),
                );
                if (updated == null) return;
                setState(() => _doc = updated);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.remove_red_eye_outlined,
                    size: iconSize,
                    color: AppColorsIM.accentPrimary,
                  ),
                  SizedBox(width: isTablet ? 8 : 6),
                  Text(
                    'Preview',
                    style: AppTypographyIM.headerS.c(AppColorsIM.accentPrimary),
                  ),
                ],
              ),
            ),
            SizedBox(width: isTablet ? 8 : 4),
          ],
        ),
        body: Stack(
          children: [
            ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 120.h),
              children: [
                Text(
                  isInvoice ? 'Invoice number' : 'Estimate number',
                  style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
                ),
                SizedBox(height: 4.h),
                TextFieldIM(
                  controller: _numberC,
                  hint: 'Number',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  showClear: true,
                ),
                SizedBox(height: 12.h),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Issued',
                            style: AppTypographyIM.bodyS.c(
                              AppColorsIM.textSecondary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          DateField(
                            hint: 'dd/mm/yyyy',
                            value: _fmt.format(_doc.issued),
                            onTap: _pickIssued,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Due',
                            style: AppTypographyIM.bodyS.c(
                              AppColorsIM.textSecondary,
                            ),
                          ),
                          SizedBox(height: 4.h),
                          DateField(
                            hint: 'dd/mm/yyyy',
                            value: _fmt.format(_doc.due),
                            onTap: _pickDue,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                BlocBuilder<ClientsCubitIM, ClientsStateIM>(
                  builder: (context, st) {
                    ClientModelIM? client;
                    if (_doc.clientId != null) {
                      client = st.clients
                          .where((c) => c.id == _doc.clientId)
                          .firstOrNull;
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Client',
                          style: AppTypographyIM.bodyS.c(
                            AppColorsIM.textSecondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        if (client == null)
                          _InkAddRowIM(
                            title: 'Add client',
                            onTap: _openSelectClient,
                          )
                        else
                          _ClientCard(client: client, onTap: _openSelectClient),
                      ],
                    );
                  },
                ),

                SizedBox(height: 16.h),
                _ItemsCardIM(items: _doc.items, onAdd: _addItem),
                SizedBox(height: 16.h),
                _SummaryCard(
                  discountValue: _moneyLabel(_doc.discount, currencySymbol),
                  taxValue: _moneyLabel(_doc.tax, currencySymbol),
                  shippingValue: _doc.type.hasShipping
                      ? _moneyLabel(_doc.shipping, currencySymbol)
                      : null,
                  onDiscount: _openDiscount,
                  onTax: _openTax,
                  onShipping: _doc.type.hasShipping ? _openShipping : null,
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Text(
                      'Total',
                      style: AppTypographyIM.bodyS.c(AppColorsIM.textPrimary),
                    ),
                    const Spacer(),
                    Text(
                      '$currencySymbol${DocCalculatorIM.total(_doc).toStringAsFixed(2)}',
                      style: AppTypographyIM.bodyL.c(AppColorsIM.textPrimary),
                    ),
                    2.horizontalSpace,
                    Text(
                      currencyCode,
                      style: AppTypographyIM.bodyL.c(AppColorsIM.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Container(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                  decoration: BoxDecoration(
                    color: AppColorsIM.mainBackgroundOne,
                    border: Border(
                      top: BorderSide(
                        color: AppColorsIM.tertiaryTertiaryOne,
                        width: 1,
                      ),
                    ),
                  ),
                  child: SizedBox(
                    height: 58.h,
                    child: ElevatedButton(
                      onPressed: _saveAndBack,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColorsIM.accentPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        widget.docToEdit != null
                            ? 'Save changes'
                            : (widget.type == DocTypeIM.invoice
                                  ? 'Create invoice'
                                  : 'Create estimate'),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w500,
                          height: 1.56,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InkAddRowIM extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  const _InkAddRowIM({required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorsIM.tertiaryTertiaryThird,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.add_circle,
                size: 24.sp,
                color: AppColorsIM.accentPrimary,
              ),
              SizedBox(width: 8.w),
              Text(
                title,
                style: AppTypographyIM.headerS.c(AppColorsIM.accentPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _moneyLabel(MoneyValueIM? v, String currencySymbol) {
  if (v == null) return 'None';
  if (v.kind == ValueKindIM.percent) return '${v.value.toStringAsFixed(0)} %';
  return '$currencySymbol${v.value.toStringAsFixed(2)}';
}

class _ItemsCardIM extends StatelessWidget {
  final List<DocItemIM> items;
  final VoidCallback onAdd;
  const _ItemsCardIM({required this.items, required this.onAdd});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Items',
          style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: AppColorsIM.tertiaryTertiaryThird,
            borderRadius: BorderRadius.circular(12.r),
          ),
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
          child: Column(
            children: [
              ...List.generate(items.length, (i) {
                final it = items[i];
                return Column(
                  children: [
                    _ItemRowIM(item: it),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColorsIM.tertiaryTertiaryTwo,
                      ),
                    ),
                  ],
                );
              }),
              InkWell(
                onTap: onAdd,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_circle,
                        size: 24.sp,
                        color: AppColorsIM.accentPrimary,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        'Add item',
                        style: AppTypographyIM.headerS.c(
                          AppColorsIM.accentPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemRowIM extends StatelessWidget {
  final DocItemIM item;
  const _ItemRowIM({required this.item});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name.trim().isEmpty ? 'Item name' : item.name.trim(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypographyIM.bodyL.c(AppColorsIM.textPrimary),
              ),
              SizedBox(height: 4.h),
              Text(
                '${_fmtNum(item.qty)}  X  ${_fmtNum(item.price)}',
                style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.lineTotal.toStringAsFixed(2),
              style: AppTypographyIM.bodyL.c(AppColorsIM.textPrimary),
            ),
            SizedBox(width: 6.w),
            Icon(
              Icons.chevron_right,
              size: 24.sp,
              color: AppColorsIM.textSecondary,
            ),
          ],
        ),
      ],
    );
  }

  static String _fmtNum(double v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('.00') ? v.toStringAsFixed(0) : s;
  }
}

class _SummaryCard extends StatelessWidget {
  final String discountValue;
  final String taxValue;
  final String? shippingValue;
  final VoidCallback onDiscount;
  final VoidCallback onTax;
  final VoidCallback? onShipping;
  const _SummaryCard({
    required this.discountValue,
    required this.taxValue,
    required this.shippingValue,
    required this.onDiscount,
    required this.onTax,
    required this.onShipping,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Summary',
          style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
        ),
        SizedBox(height: 4.h),
        Container(
          decoration: BoxDecoration(
            color: AppColorsIM.tertiaryTertiaryThird,
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            children: [
              _SummaryLine(
                title: 'Discount',
                value: discountValue,
                onTap: onDiscount,
              ),
              _SummaryLine(title: 'Tax', value: taxValue, onTap: onTax),
              if (shippingValue != null && onShipping != null) ...[
                _SummaryLine(
                  title: 'Shipping',
                  value: shippingValue!,
                  onTap: onShipping!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String title;
  final String value;
  final VoidCallback onTap;
  const _SummaryLine({
    required this.title,
    required this.value,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: AppTypographyIM.bodyS.c(AppColorsIM.textPrimary),
              ),
            ),
            Text(
              value,
              style: AppTypographyIM.bodyL.c(
                value == 'None'
                    ? AppColorsIM.textSecondary
                    : AppColorsIM.textPrimary,
              ),
            ),
            SizedBox(width: 6.w),
            Icon(
              Icons.chevron_right,
              size: 24.sp,
              color: value == 'None'
                  ? AppColorsIM.textSecondary
                  : AppColorsIM.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ClientCard extends StatelessWidget {
  final ClientModelIM client;
  final VoidCallback onTap;
  const _ClientCard({required this.client, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorsIM.tertiaryTertiaryThird,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
          child: Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                padding: EdgeInsets.all(10.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColorsIM.accentSecondary,
                  borderRadius: BorderRadius.circular(100.r),
                ),
                child: Text(
                  client.initials,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w500,
                    height: 1.56,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      client.name.trim().isEmpty
                          ? 'Client'
                          : client.name.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyIM.bodyL.c(AppColorsIM.textPrimary),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      client.email.trim().isEmpty
                          ? client.phone.trim()
                          : client.email.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
                    ),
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
