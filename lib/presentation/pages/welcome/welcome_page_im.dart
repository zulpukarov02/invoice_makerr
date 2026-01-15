import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:invoice_maker/presentation/cubit/adapty/adapty_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/settings/widgets/create_business_account_page_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class WelcomePageIM extends StatefulWidget {
  const WelcomePageIM({super.key});

  @override
  State<WelcomePageIM> createState() => _WelcomePageIMState();
}

class _WelcomePageIMState extends State<WelcomePageIM> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const <_WelcomeDataIM>[
    _WelcomeDataIM(
      title: 'Create Invoices\nInstantly',
      subtitle:
          'Save time by creating polished invoices quickly and sending them to clients in seconds.',
      image: 'assets/images/welcome_iphone_1.png',
    ),
    _WelcomeDataIM(
      title: 'Track Payments\nEffortlessly',
      subtitle:
          'See paid and pending invoices at a glance and stay on top of your cash flow at all times.',
      image: 'assets/images/welcome_iphone_2.png',
    ),
    _WelcomeDataIM(
      title: 'Visualize Your\nWorkflow',
      subtitle:
          'See how many invoices and estimates you create each day with an easy-to-read activity calendar.',
      image: 'assets/images/welcome_iphone_3.png',
    ),
  ];

  // Future<void> _finish() async {
  //   final settingsBox = Hive.box('settings');
  //   await settingsBox.put('welcome_seen', true);

  //   if (!mounted) return;
  //   Navigator.of(context).pushReplacement(
  //     MaterialPageRoute(builder: (_) => const CreateBusinessAccountPageIM()),
  //   );
  // }
  Future<void> _finish() async {
    final settingsBox = Hive.box('settings');
    await settingsBox.put('welcome_seen', true);

    if (!mounted) return;

    // Показываем пейволл, но не даем ошибке остановить приложение
    try {
      await context.read<AdaptyCubitIM>().showPaywall();
    } catch (e) {
      debugPrint('Failed to show paywall: $e');
    }

    // Переходим к созданию профиля в любом случае
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CreateBusinessAccountPageIM()),
    );
  }

  void _nextOrFinish() {
    if (_index >= _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColorsIM.tertiaryTertiaryOne,
      body: SafeArea(
        child: PageView.builder(
          controller: _controller,
          itemCount: _pages.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (_, i) {
            return _WelcomeSlideIM(
              data: _pages[i],
              index: _index,
              count: _pages.length,
              onContinue: _nextOrFinish,
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeSlideIM extends StatelessWidget {
  const _WelcomeSlideIM({
    required this.data,
    required this.index,
    required this.count,
    required this.onContinue,
  });

  final _WelcomeDataIM data;
  final int index;
  final int count;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: 10.h),
            child: Image.asset(data.image, width: 310.w, fit: BoxFit.contain),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 24,
                  offset: Offset(0, -6),
                  color: Color(0x14000000),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: AppTypographyIM.headerL.c(AppColorsIM.textPrimary),
                ),
                8.verticalSpace,
                Text(
                  data.subtitle,
                  style: AppTypographyIM.bodyS.copyWith(
                    color: AppColorsIM.textSecondary,
                  ),
                ),
                24.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  height: 58.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColorsIM.accentPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    onPressed: onContinue,
                    child: Text(
                      'Continue',
                      style: AppTypographyIM.headerS.c(
                        AppColorsIM.mainBackgroundOne,
                      ),
                    ),
                  ),
                ),
                5.verticalSpace,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WelcomeDataIM {
  final String title;
  final String subtitle;
  final String image;

  const _WelcomeDataIM({
    required this.title,
    required this.subtitle,
    required this.image,
  });
}
