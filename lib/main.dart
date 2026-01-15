import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invoice_maker/data/adapty/adapty_service_im.dart';
import 'package:invoice_maker/data/clients/clients_service_im.dart';
import 'package:invoice_maker/data/docs/docs_service_im.dart';
import 'package:invoice_maker/presentation/cubit/adapty/adapty_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/bottomnavbar/bottomnavbar_im.dart';
import 'package:invoice_maker/presentation/pages/welcome/welcome_page_im.dart';
import 'package:invoice_maker/presentation/pages/settings/widgets/create_business_account_page_im.dart';
import 'package:invoice_maker/data/settings/settings_keys_im.dart';
import 'package:invoice_maker/data/settings/settings_service_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await Hive.initFlutter();
  await Hive.openBox(SettingsKeysIM.box);
  await Hive.openBox('clients');
  await Hive.openBox('docs');
  await Hive.openBox<int>('client_colors');
  final adaptyService = AdaptyServiceIM();
  final adaptyCubit = AdaptyCubitIM(adaptyService);
  await adaptyCubit.init();

  runApp(BlocProvider.value(value: adaptyCubit, child: const InvoiceMaker()));
}

class InvoiceMaker extends StatelessWidget {
  const InvoiceMaker({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsBox = Hive.box(SettingsKeysIM.box);
    final clientsBox = Hive.box('clients');

    Widget start() {
      if (!SettingsServiceIM(settingsBox).welcomeSeen) {
        return const WelcomePageIM();
      }
      if (!SettingsServiceIM(settingsBox).businessCreated) {
        return const CreateBusinessAccountPageIM();
      }
      return const BottomRootIM();
    }

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  SettingsCubitIM(SettingsServiceIM(settingsBox))..load(),
            ),
            BlocProvider(
              create: (_) =>
                  ClientsCubitIM(ClientsServiceIM(clientsBox))..load(),
            ),
            BlocProvider(create: (_) => DocsCubitIM(DocsServiceIM())..load()),
          ],
          child: MaterialApp(
            theme: ThemeData(
              useMaterial3: true,
              bottomSheetTheme: const BottomSheetThemeData(
                constraints: BoxConstraints(maxWidth: double.infinity),
              ),
            ),
            debugShowCheckedModeBanner: false,
            home: start(),
          ),
        );
      },
    );
  }
}
