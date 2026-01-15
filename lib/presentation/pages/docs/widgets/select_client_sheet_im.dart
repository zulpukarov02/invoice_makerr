import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';

import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_state_im.dart';
import 'package:invoice_maker/presentation/pages/clients/widgets/add_edit_client_im.dart';

class SelectClientSheetIM extends StatefulWidget {
  const SelectClientSheetIM({super.key});

  @override
  State<SelectClientSheetIM> createState() => _SelectClientSheetIMState();
}

class _SelectClientSheetIMState extends State<SelectClientSheetIM> {
  final _searchC = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchC.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchC.dispose();
    super.dispose();
  }

  List<ClientModelIM> _filter(List<ClientModelIM> all) {
    final q = _searchC.text.trim().toLowerCase();
    if (q.isEmpty) return all;

    return all.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.email.toLowerCase().contains(q) ||
          c.phone.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openCreateClient() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) =>
          const AddEditClientSheetIM(mode: ClientSheetModeIM.create),
    );

    if (result == null) return;

    await context.read<ClientsCubitIM>().addClient(result);

    final st = context.read<ClientsCubitIM>().state;
    if (!mounted) return;
    if (st.clients.isNotEmpty) {
      Navigator.pop<String>(context, st.clients.last.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return SafeArea(
      top: false,
      bottom: false,
      child: Material(
        color: Colors.transparent,
        child: Container(
          height: h * 0.92,
          decoration: BoxDecoration(
            color: AppColorsIM.mainBackgroundOne,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
          ),
          child: Column(
            children: [
              SizedBox(height: 10.h),
              Container(
                width: 36.w,
                height: 5.h,
                decoration: BoxDecoration(
                  color: const Color(0x66535353),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              SizedBox(height: 10.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Text(
                      'Clients',
                      style: AppTypographyIM.headerM.c(AppColorsIM.textPrimary),
                    ),
                    const Spacer(),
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
              ),

              SizedBox(height: 6.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: _SearchIM(controller: _searchC),
              ),

              SizedBox(height: 12.h),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Clients list',
                    style: AppTypographyIM.captionM.c(
                      AppColorsIM.textSecondary,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10.h),

              Expanded(
                child: BlocBuilder<ClientsCubitIM, ClientsStateIM>(
                  builder: (context, state) {
                    final list = _filter(state.clients);

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: state.clients.isEmpty
                              ? _EmptyClientsIM()
                              : ListView.separated(
                                  padding: EdgeInsets.fromLTRB(
                                    16.w,
                                    0,
                                    16.w,
                                    110.h,
                                  ),
                                  itemCount: list.length,
                                  separatorBuilder: (_, __) =>
                                      SizedBox(height: 10.h),
                                  itemBuilder: (_, i) {
                                    final c = list[i];
                                    return _ClientTileIM(
                                      client: c,
                                      onTap: () => Navigator.pop(context, c.id),
                                    );
                                  },
                                ),
                        ),

                        Positioned(
                          left: 16.w,
                          right: 16.w,
                          bottom: 16.h,
                          child: SizedBox(
                            height: 58.h,
                            child: ElevatedButton(
                              onPressed: _openCreateClient,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColorsIM.accentPrimary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              child: Text(
                                'Create new client',
                                style: AppTypographyIM.headerS.c(
                                  AppColorsIM.mainBackgroundOne,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchIM extends StatelessWidget {
  final TextEditingController controller;
  const _SearchIM({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44.h,
      padding: EdgeInsets.only(left: 12.w, right: 8.w),
      decoration: BoxDecoration(
        color: AppColorsIM.tertiaryTertiaryThird,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(
            CupertinoIcons.search,
            size: 18.sp,
            color: AppColorsIM.textSecondary,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: controller,
              style: AppTypographyIM.bodyS.c(AppColorsIM.textPrimary),
              decoration: InputDecoration(
                border: InputBorder.none,
                isCollapsed: true,
                hintText: 'Search by client name...',
                hintStyle: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            InkWell(
              onTap: controller.clear,
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.all(4.r),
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

class _ClientTileIM extends StatelessWidget {
  final ClientModelIM client;
  final VoidCallback onTap;

  const _ClientTileIM({required this.client, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColorsIM.tertiaryTertiaryThird,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
          child: Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColorsIM.accentSecondary,
                  borderRadius: BorderRadius.circular(1000),
                ),
                child: Text(
                  (client.initials.isEmpty ? 'C' : client.initials),
                  style: AppTypographyIM.bodyL
                      .c(AppColorsIM.mainBackgroundOne)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              SizedBox(width: 10.w),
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
                      style: AppTypographyIM.bodyM
                          .c(AppColorsIM.textPrimary)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      client.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypographyIM.captionM.c(
                        AppColorsIM.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 22.sp,
                color: AppColorsIM.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyClientsIM extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: 90.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'No clients yet',
              style: AppTypographyIM.bodyM
                  .c(AppColorsIM.textPrimary)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6.h),
            Text(
              "You haven't added any clients yet. Tap the button\nbelow to add your first one.",
              textAlign: TextAlign.center,
              style: AppTypographyIM.captionM.c(AppColorsIM.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
