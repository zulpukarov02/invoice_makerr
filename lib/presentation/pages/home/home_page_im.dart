import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_status_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/presentation/components/loading_dots_im.dart';
import 'package:invoice_maker/presentation/cubit/adapty/adapty_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_state_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/docs/preview_doc_page_im.dart';
import 'package:invoice_maker/presentation/pages/docs/widgets/date_picker_im.dart';
import 'package:invoice_maker/presentation/pages/home/widgets/chips_im.dart';
import 'package:invoice_maker/presentation/pages/home/widgets/docs_list_im.dart';
import 'package:invoice_maker/presentation/pages/home/widgets/empty_docs_state_im.dart';
import 'package:invoice_maker/presentation/pages/home/widgets/search_field_im.dart';
import 'package:invoice_maker/presentation/pages/home/widgets/segmented_im.dart';
import 'package:invoice_maker/presentation/pages/settings/settings_page_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_state_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/doc_calculator_im.dart';
import 'home_filter_im.dart';
import '../docs/create_doc_page_im.dart';

class HomePageIM extends StatefulWidget {
  const HomePageIM({super.key});

  @override
  State<HomePageIM> createState() => _HomePageIMState();
}

class _HomePageIMState extends State<HomePageIM> {
  DocTypeIM _type = DocTypeIM.invoice;
  HomeStatusFilterIM _filter = HomeStatusFilterIM.all;

  final _searchC = TextEditingController();
  final _searchFocus = FocusNode();

  bool _searchFocused = false;

  DateTime? _calendarDate;
  final bool _calendarFromMode = false;
  bool get _searchActive => _searchFocused || _searchC.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchC.addListener(() => setState(() {}));

    _searchFocus.addListener(() {
      if (!mounted) return;
      setState(() => _searchFocused = _searchFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _searchC.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _cancelSearch() {
    _searchC.clear();
    _searchFocus.unfocus();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    final double iconSize = isTablet ? 28.0 : 24.0;
    const btnConstraints = BoxConstraints(minWidth: 44, minHeight: 44);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColorsIM.mainBackgroundOne,
        resizeToAvoidBottomInset: false,
        appBar: _searchActive
            ? null
            : AppBar(
                backgroundColor: AppColorsIM.mainBackgroundOne,
                elevation: 0,
                scrolledUnderElevation: 0,
                centerTitle: true,
                leading: IconButton(
                  constraints: btnConstraints,
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    Icons.settings_outlined,
                    color: AppColorsIM.textPrimary,
                    size: iconSize,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  ),
                ),

                title: SegmentedIM(
                  type: _type,
                  onChanged: (t) => setState(() {
                    _type = t;
                    _filter = HomeStatusFilterIM.all;
                  }),
                ),
                actions: [
                  IconButton(
                    constraints: btnConstraints,
                    padding: EdgeInsets.zero,
                    icon: SizedBox(
                      width: iconSize,
                      height: iconSize,
                      child: Image.asset(
                        'assets/icons/calendar.png',
                        fit: BoxFit.contain,
                        color: _calendarDate != null
                            ? AppColorsIM.accentPrimary
                            : AppColorsIM.textPrimary,
                      ),
                    ),
                    onPressed: () async {
                      final d = await showDatePickerIM(
                        context: context,
                        initialDate: _calendarDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (d != null) setState(() => _calendarDate = d);
                    },
                  ),
                  SizedBox(width: isTablet ? 12 : 8),
                ],
              ),

        body: SafeArea(
          child: BlocBuilder<DocsCubitIM, DocsStateIM>(
            builder: (context, docsState) {
              if (docsState.loading) {
                return const Center(child: LoadingDotsIM());
              }

              return BlocBuilder<ClientsCubitIM, ClientsStateIM>(
                builder: (context, clientState) {
                  final byId = {for (final c in clientState.clients) c.id: c};
                  final docs = _applyFilters(docsState.docs, byId);

                  final currencySymbol = context.select(
                    (SettingsCubitIM c) => c.state.currencySymbol,
                  );
                  final balance = _calcBalance(docsState.docs);
                  final pending = _calcPending(docsState.docs);

                  return Stack(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                        child: Column(
                          children: [
                            SearchBarIM(
                              controller: _searchC,
                              focusNode: _searchFocus,
                              onCancel: _cancelSearch,
                            ),
                            12.verticalSpace,
                            if (!_searchActive) ...[
                              _BalanceCardIM(
                                balance: balance,
                                pending: pending,
                                currencySymbol: currencySymbol,
                              ),
                              12.verticalSpace,
                              Align(
                                alignment: Alignment.centerLeft,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Text(
                                    _type == DocTypeIM.invoice
                                        ? 'Recent invoices'
                                        : 'Recent estimates',
                                    key: ValueKey(_type),
                                    style: TextStyle(
                                      color: AppColorsIM.textPrimary,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              8.verticalSpace,
                              ChipsIM(
                                type: _type,
                                current: _filter,
                                onChanged: (f) => setState(() => _filter = f),
                              ),
                              6.verticalSpace,
                            ],
                            Expanded(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: _buildListSection(
                                  docs,
                                  clientState.clients,
                                  currencySymbol,
                                  _searchActive && docs.isEmpty,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildActionButtons(docs.isEmpty),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool isEmpty) {
    if (_searchActive) return const SizedBox.shrink();

    if (isEmpty) {
      return _CreateFullButtonIM(
        type: _type,
        onTap: () => _openCreate(context),
      );
    }

    return Positioned(
      right: 16.w,
      bottom: 16.h,
      child: _CreateFloatingButtonIM(
        type: _type,
        onTap: () => _openCreate(context),
      ),
    );
  }

  Widget _buildListSection(
    List<DocModelIM> docs,
    List<ClientModelIM> clients,
    String symbol,
    bool isSearchEmpty,
  ) {
    if (isSearchEmpty) {
      return const EmptyDataStateIM(
        key: ValueKey('empty_search'),
        isSearch: true,
      );
    }
    if (docs.isEmpty) {
      return EmptyDataStateIM(key: ValueKey('empty_type'), type: _type);
    }

    return DocsListIM(
      key: ValueKey('list_${_type.name}_${_filter.name}'),
      docs: docs,
      type: _type,
      clients: clients,
      currencySymbol: symbol,
      onOpen: (doc) => _openPreviewAndEdit(context, doc),
      onDelete: (doc) => _handleDelete(context, doc),
      onToggleStatus: (doc) => _handleStatusToggle(context, doc),
    );
  }

  List<DocModelIM> _applyFilters(
    List<DocModelIM> all,
    Map<String, ClientModelIM> byId,
  ) {
    final q = _searchC.text.trim().toLowerCase();
    final cut = _calendarDate == null ? null : _dateOnly(_calendarDate!);
    return all
        .where((d) => d.type == _type)
        .where((d) => _filter.matchStatus(d.status))
        .where((d) {
          if (q.isEmpty) return true;
          final client = d.clientId == null ? null : byId[d.clientId!];
          final name = client?.name.toLowerCase() ?? '';
          final email = client?.email.toLowerCase() ?? '';
          final phone = client?.phone.toLowerCase() ?? '';
          return d.number.toLowerCase().contains(q) ||
              name.contains(q) ||
              email.contains(q) ||
              phone.contains(q);
        })
        .where((d) {
          if (cut == null) return true;
          final issued = _dateOnly(d.issued);
          if (_calendarFromMode) return !issued.isBefore(cut);
          return !issued.isAfter(cut);
        })
        .toList()
      ..sort((a, b) => b.issued.compareTo(a.issued));
  }

  double _calcBalance(List<DocModelIM> all) {
    final docs = all.where((d) => d.type == _type);
    return docs
        .where((d) => d.status == DocStatusIM.paid)
        .fold(0.0, (s, d) => s + DocCalculatorIM.total(d));
  }

  double _calcPending(List<DocModelIM> all) {
    final docs = all.where((d) => d.type == _type);
    return docs
        .where((d) => d.status != DocStatusIM.paid)
        .fold(0.0, (s, d) => s + DocCalculatorIM.total(d));
  }

  Future<void> _openPreviewAndEdit(BuildContext context, DocModelIM doc) async {
    final updated = await Navigator.push<DocModelIM>(
      context,
      MaterialPageRoute(
        builder: (_) => PreviewDocPageIM(doc: doc, isNew: false),
      ),
    );

    if (!mounted) return;

    if (updated != null) {
      context.read<DocsCubitIM>().upsert(updated);
    } else {
      context.read<DocsCubitIM>().load();
    }
  }

  // Future<void> _openCreate(BuildContext context) async {
  //   await Navigator.push(
  //     context,
  //     MaterialPageRoute(builder: (_) => CreateDocPageIM(type: _type)),
  //   );
  //   if (!mounted) return;
  //   context.read<DocsCubitIM>().load();
  // }

  // В файле home_page_im.dart обновите метод _openCreate
  // Future<void> _openCreate(BuildContext context) async {
  //   final docsCubit = context.read<DocsCubitIM>();
  //   final adapty = context.read<AdaptyCubitIM>();

  //   if (!docsCubit.canCreateNew(_type, adapty.state.isPremium)) {
  //     await adapty.showPaywall();
  //     return;
  //   }

  //   await Navigator.push(
  //     context,
  //     MaterialPageRoute(builder: (_) => CreateDocPageIM(type: _type)),
  //   );
  //   if (!mounted) return;
  //   context.read<DocsCubitIM>().load();
  // }
  Future<void> _openCreate(BuildContext context) async {
    final docsCubit = context.read<DocsCubitIM>();
    final adapty = context.read<AdaptyCubitIM>();

    // Проверяем лимит для текущего типа документа (Invoice или Estimate)
    if (!docsCubit.canCreateNew(_type, adapty.state.isPremium)) {
      // Если лимит исчерпан — показываем пейволл
      await adapty.showPaywall();
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CreateDocPageIM(type: _type)),
    );
    context.read<DocsCubitIM>().load();
  }

  void _handleDelete(BuildContext context, DocModelIM doc) {
    context.read<DocsCubitIM>().delete(doc.id);
  }

  void _handleStatusToggle(BuildContext context, DocModelIM doc) {
    DocStatusIM newStatus;
    switch (doc.status) {
      case DocStatusIM.pending:
        newStatus = DocStatusIM.paid;
        break;
      case DocStatusIM.paid:
        newStatus = DocStatusIM.unpaid;
        break;
      case DocStatusIM.unpaid:
        newStatus = DocStatusIM.pending;
        break;
    }

    final updatedDoc = doc.copyWith(status: newStatus);
    context.read<DocsCubitIM>().upsert(updatedDoc);
  }
}

class _CreateFullButtonIM extends StatelessWidget {
  final DocTypeIM type;
  final VoidCallback onTap;

  const _CreateFullButtonIM({required this.type, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          child: SizedBox(
            height: 58.h,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorsIM.accentPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                elevation: 0,
              ),
              child: Text(
                type == DocTypeIM.invoice
                    ? 'Create invoice'
                    : 'Create estimate',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateFloatingButtonIM extends StatelessWidget {
  final DocTypeIM type;
  final VoidCallback onTap;

  const _CreateFloatingButtonIM({required this.type, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColorsIM.accentPrimary,
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        elevation: 4,
      ),
      child: Text(
        type == DocTypeIM.invoice ? 'Create invoice' : 'Create estimate',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _BalanceCardIM extends StatelessWidget {
  final double balance;
  final double pending;
  final String currencySymbol;

  const _BalanceCardIM({
    required this.balance,
    required this.pending,
    required this.currencySymbol,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Balance',
            style: TextStyle(
              color: AppColorsIM.textSecondary,
              fontSize: isTablet ? 12 : 12.sp,
              fontFamily: 'Roboto',
            ),
          ),
          SizedBox(height: isTablet ? 4 : 4.h),
          Text(
            '$currencySymbol${balance.toStringAsFixed(2)}',
            style: TextStyle(
              color: AppColorsIM.textPrimary,
              fontSize: isTablet ? 28 : 28.sp,
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: isTablet ? 2 : 2.h),
          Text(
            'Pending: $currencySymbol${pending.toStringAsFixed(2)}',
            style: TextStyle(
              color: AppColorsIM.textSecondary,
              fontSize: isTablet ? 12 : 12.sp,
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }
}
