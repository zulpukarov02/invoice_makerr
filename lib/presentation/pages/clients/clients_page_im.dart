import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_state_im.dart';
import 'package:invoice_maker/presentation/pages/clients/widgets/client_options_sheet_im.dart';
import 'package:invoice_maker/presentation/pages/home/widgets/empty_docs_state_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/presentation/pages/clients/widgets/add_edit_client_im.dart';
import 'package:invoice_maker/presentation/pages/clients/widgets/clients_list_im.dart';

enum ClientAction { edit, delete }

class ClientsPageIM extends StatelessWidget {
  const ClientsPageIM({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsIM.mainBackgroundOne,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clients',
                    style: TextStyle(
                      color: AppColorsIM.textPrimary,
                      fontSize: 24.sp,
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w700,
                      height: 1.33,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Expanded(
                    child: BlocBuilder<ClientsCubitIM, ClientsStateIM>(
                      builder: (context, state) {
                        final list = state.clients;

                        if (list.isEmpty) {
                          return EmptyDataStateIM(isClient: true);
                        }

                        return ClientsListIM(
                          clients: list,
                          onMore: (c) => _openMore(context, c),
                          onEdit: (c) => _openEdit(context, c),
                          onDelete: (c) {
                            context.read<ClientsCubitIM>().delete(c.id);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: BlocBuilder<ClientsCubitIM, ClientsStateIM>(
                  builder: (context, state) {
                    final hasMany = state.clients.length > 1;

                    return Container(
                      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                      child: hasMany
                          ? Align(
                              alignment: Alignment.centerRight,
                              child: SizedBox(
                                height: 58.h,
                                child: ElevatedButton(
                                  onPressed: () => _openCreate(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColorsIM.accentPrimary,
                                    elevation: 0,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 24.w,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18.r),
                                    ),
                                  ),
                                  child: Text(
                                    'Add client',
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
                            )
                          : SizedBox(
                              height: 58.h,
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => _openCreate(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColorsIM.accentPrimary,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                ),
                                child: Text(
                                  'Add client',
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
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<T?> _showIMSheet<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.5),
      constraints: const BoxConstraints(maxWidth: double.infinity), // 👈 ключ
      builder: (sheetCtx) => FractionallySizedBox(
        widthFactor: 1, // 👈 чтобы заняло всю доступную ширину
        child: builder(sheetCtx),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final result = await _showIMSheet<Map<String, dynamic>>(
      context,
      builder: (_) =>
          const AddEditClientSheetIM(mode: ClientSheetModeIM.create),
    );

    if (result == null) return;
    context.read<ClientsCubitIM>().addClient(result);
  }

  Future<void> _openEdit(BuildContext context, ClientModelIM initial) async {
    final result = await _showIMSheet<Map<String, dynamic>>(
      context,
      builder: (_) => AddEditClientSheetIM(
        mode: ClientSheetModeIM.edit,
        initial: initial.toMap(),
      ),
    );

    if (result == null) return;
    context.read<ClientsCubitIM>().updateClient(initial.id, result);
  }

  Future<void> _openMore(BuildContext context, ClientModelIM client) async {
    final action = await _showIMSheet<ClientAction>(
      context,
      builder: (sheetCtx) => ClientOptionsSheetIM(
        client: client,
        onEdit: () => Navigator.of(sheetCtx).pop(ClientAction.edit),
        onDelete: () => Navigator.of(sheetCtx).pop(ClientAction.delete),
      ),
    );

    if (!context.mounted) return;

    switch (action) {
      case ClientAction.edit:
        await _openEdit(context, client);
        break;
      case ClientAction.delete:
        context.read<ClientsCubitIM>().delete(client.id);
        break;
      default:
        break;
    }
  }
}
