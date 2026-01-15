import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/presentation/cubit/adapty/adapty_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_state_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_state_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_templates/doc_colors_im.dart';
import 'package:invoice_maker/presentation/pages/docs/preview_renderer_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class DocCustomizationPageIM extends StatefulWidget {
  final DocModelIM doc;
  const DocCustomizationPageIM({super.key, required this.doc});

  @override
  State<DocCustomizationPageIM> createState() => _DocCustomizationPageIMState();
}

class _DocCustomizationPageIMState extends State<DocCustomizationPageIM> {
  late DocModelIM _doc;

  ui.Image? _previewImage;
  bool _loading = false;
  Object? _error;

  int _token = 0;
  Timer? _debounce;

  bool _renderInFlight = false;
  bool _pendingRender = false;

  @override
  void initState() {
    super.initState();
    _doc = widget.doc;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scheduleRender();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    final img = _previewImage;
    _previewImage = null;
    img?.dispose();
    super.dispose();
  }

  void _scheduleRender() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _renderPreview);
  }

  ClientModelIM? _findClient(List<ClientModelIM> clients, String? clientId) {
    if (clientId == null) return null;
    for (final c in clients) {
      if (c.id == clientId) return c;
    }
    return null;
  }

  Future<void> _renderPreview() async {
    if (!mounted) return;

    if (_renderInFlight) {
      _pendingRender = true;
      return;
    }

    _renderInFlight = true;
    _pendingRender = false;

    final t = ++_token;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final settings = context.read<SettingsCubitIM>().state;

      final profile = settings.profile;
      if (profile == null) {
        if (!mounted || t != _token) return;
        setState(() {
          _loading = false;
          _error = 'Business profile is not set up';
        });
        return;
      }

      final clients = context.read<ClientsCubitIM>().state.clients;
      final client = _findClient(clients, _doc.clientId);

      final img = await PreviewRendererIM.renderPage0Image(
        doc: _doc,
        business: profile,
        client: client,
        currency: settings.currencySymbol,
        dpi: 72.0,
        timeout: const Duration(seconds: 30),
      );

      if (!mounted || t != _token) {
        img.dispose();
        return;
      }

      final old = _previewImage;
      setState(() {
        _previewImage = img;
        _loading = false;
      });

      if (old != null && old != img) {
        Future.delayed(const Duration(milliseconds: 100), old.dispose);
      }
    } catch (e) {
      if (!mounted || t != _token) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    } finally {
      _renderInFlight = false;

      if (_pendingRender && mounted) {
        _scheduleRender();
      }
    }
  }

  void _applyDefaultColorForTemplate(int templateIndex) {
    if (templateIndex < 2) return;

    int colorIndex;
    switch (templateIndex) {
      case 2:
        colorIndex = 0;
        break;
      case 3:
        colorIndex = 3;
        break;
      case 4:
        colorIndex = 9;
        break;
      default:
        colorIndex = 0;
    }

    _doc = _doc.copyWith(
      accentColor: kPrimaryColors[colorIndex],
      stripeColor: kStripeColors[colorIndex],
    );
  }

  bool get _canChangeColor => _doc.templateIndex >= 1;

  @override
  Widget build(BuildContext context) {
    const kTemplatesCount = 5;

    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsCubitIM, SettingsStateIM>(
          listenWhen: (p, c) => p.profile == null && c.profile != null,
          listener: (_, __) => _scheduleRender(),
        ),
        BlocListener<ClientsCubitIM, ClientsStateIM>(
          listenWhen: (p, c) => p.clients.isEmpty && c.clients.isNotEmpty,
          listener: (_, __) => _scheduleRender(),
        ),
      ],
      child: Scaffold(
        backgroundColor: AppColorsIM.mainBackgroundOne,
        appBar: AppBar(
          backgroundColor: AppColorsIM.mainBackgroundOne,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              color: AppColorsIM.textPrimary,
              size: 20.sp,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: Text(
            'Custom estimate',
            style: AppTypographyIM.headerS.c(AppColorsIM.textPrimary),
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1 / 1.414,
                    child: Stack(
                      children: [
                        if (_error != null)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Preview failed:\n$_error',
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: _renderPreview,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else if (_previewImage == null)
                          const Center(child: CupertinoActivityIndicator())
                        else
                          Positioned.fill(
                            child: RawImage(
                              image: _previewImage,
                              fit: BoxFit.contain,
                              alignment: Alignment.topCenter,
                            ),
                          ),

                        if (_loading)
                          const Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: CupertinoActivityIndicator(),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(
              height: 100.h,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                scrollDirection: Axis.horizontal,
                itemCount: kTemplatesCount,
                separatorBuilder: (_, __) => SizedBox(width: 8.w),
                itemBuilder: (_, i) {
                  final selected = i == _doc.templateIndex;

                  final isPremiumUser = context
                      .watch<AdaptyCubitIM>()
                      .state
                      .isPremium;
                  final isLocked = !isPremiumUser && i > 0;

                  return GestureDetector(
                    onTap: () {
                      if (isLocked) {
                        context.read<AdaptyCubitIM>().showPaywall();
                        return;
                      }
                      setState(() {
                        _doc = _doc.copyWith(templateIndex: i);
                        _applyDefaultColorForTemplate(i);
                      });
                      _scheduleRender();
                    },
                    child: Container(
                      width: 72.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5.r),
                        border: Border.all(
                          color: selected
                              ? AppColorsIM.accentPrimary
                              : Colors.transparent,
                          width: 1.w,
                        ),
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(5.r),
                            child: Image.asset(
                              'assets/templates/t$i.png',
                              fit: BoxFit.cover,
                              width: 72.w,
                            ),
                          ),

                          if (isLocked)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.4),
                                  borderRadius: BorderRadius.circular(5.r),
                                ),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Image.asset(
                                        'assets/icons/star.png',
                                        width: 13.w,
                                        height: 13.w,
                                      ),
                                      3.6.horizontalSpace,
                                      Text(
                                        "Try",
                                        style: AppTypographyIM.captionL.c(
                                          Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _canChangeColor
                  ? Column(
                      key: const ValueKey('color_picker_visible'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        16.verticalSpace,
                        SizedBox(
                          height: 48.h,
                          child: ListView.separated(
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            scrollDirection: Axis.horizontal,
                            itemCount: kPrimaryColors.length,
                            separatorBuilder: (_, __) => SizedBox(width: 10.w),
                            itemBuilder: (_, index) {
                              final colorInt = kPrimaryColors[index];
                              final selected = colorInt == _doc.accentColor;

                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _doc = _doc.copyWith(
                                      accentColor: kPrimaryColors[index],
                                      stripeColor: kStripeColors[index],
                                    );
                                  });
                                  _scheduleRender();
                                },
                                child: Container(
                                  width: 48.w,
                                  height: 48.w,
                                  decoration: BoxDecoration(
                                    color: Color(colorInt),
                                    borderRadius: BorderRadius.circular(10.r),
                                    border: selected
                                        ? Border.all(
                                            color: AppColorsIM.accentPrimary,
                                            width: 2,
                                          )
                                        : null,
                                  ),
                                  child: selected
                                      ? Center(
                                          child: Image.asset(
                                            'assets/icons/checked_circle.png',
                                            width: 48.w,
                                            height: 48.w,
                                          ),
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(key: ValueKey('color_picker_hidden')),
            ),

            12.verticalSpace,

            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
                child: Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 58.h,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColorsIM.tertiaryTertiaryThird,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Cancel',
                            style: AppTypographyIM.headerS.c(
                              AppColorsIM.accentPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: SizedBox(
                        height: 58.h,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColorsIM.accentPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          onPressed: () {
                            final isPremiumUser = context
                                .read<AdaptyCubitIM>()
                                .state
                                .isPremium;

                            if (!isPremiumUser && _doc.templateIndex != 0) {
                              context.read<AdaptyCubitIM>().showPaywall();
                              return;
                            }

                            Navigator.pop(context, _doc);
                          },
                          child: Text(
                            'Save',
                            style: AppTypographyIM.headerS.c(
                              AppColorsIM.mainBackgroundOne,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
