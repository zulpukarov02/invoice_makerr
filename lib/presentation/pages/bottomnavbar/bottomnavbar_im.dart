import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/presentation/cubit/adapty/adapty_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/home/home_page_im.dart';
import 'package:invoice_maker/presentation/pages/clients/clients_page_im.dart';
import 'package:invoice_maker/presentation/pages/statistic/statistic_page_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';

class BottomRootIM extends StatefulWidget {
  const BottomRootIM({super.key});

  @override
  State<BottomRootIM> createState() => _BottomRootIMState();
}

class _BottomRootIMState extends State<BottomRootIM> {
  int _index = 0;

  final _pages = const [HomePageIM(), StatisticPageIM(), ClientsPageIM()];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adapty = context.read<AdaptyCubitIM>();
      if (!adapty.state.isPremium) {
        adapty.showPaywall();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsIM.mainBackgroundOne,
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: AppColorsIM.mainBackgroundOne,
            border: Border(
              top: BorderSide(
                color: AppColorsIM.tertiaryTertiaryOne,
                width: 1.w,
              ),
            ),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
            ),
            child: BottomNavigationBar(
              currentIndex: _index,
              onTap: (i) => setState(() => _index = i),
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              enableFeedback: false,
              backgroundColor: AppColorsIM.mainBackgroundOne,
              selectedItemColor: AppColorsIM.accentPrimary,
              unselectedItemColor: AppColorsIM.textSecondary,
              selectedFontSize: 10.sp,
              unselectedFontSize: 10.sp,
              items: [
                BottomNavigationBarItem(
                  icon: _AssetIconIM(
                    'assets/icons/home.png',
                    selected: _index == 0,
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: _AssetIconIM(
                    'assets/icons/statistic.png',
                    selected: _index == 1,
                  ),
                  label: 'Statistic',
                ),
                BottomNavigationBarItem(
                  icon: _AssetIconIM(
                    'assets/icons/clients.png',
                    selected: _index == 2,
                  ),
                  label: 'Clients',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AssetIconIM extends StatelessWidget {
  final String path;
  final bool selected;

  const _AssetIconIM(this.path, {required this.selected});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      width: 24.w,
      height: 24.w,
      color: selected ? AppColorsIM.accentPrimary : AppColorsIM.textSecondary,
    );
  }
}
