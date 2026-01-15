import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_model_im.dart';
import 'package:invoice_maker/data/docs/models/doc_status_im.dart';
import 'package:invoice_maker/data/docs/models/doc_type_im.dart';
import 'package:invoice_maker/presentation/cubit/adapty/adapty_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/clients/clients_state_im.dart';
import 'package:invoice_maker/presentation/cubit/docs/docs_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_state_im.dart';
import 'package:invoice_maker/presentation/pages/docs/doc_customization_page_im.dart';
import 'package:invoice_maker/presentation/pages/docs/preview_renderer_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import 'create_doc_page_im.dart';
import 'widgets/doc_status_sheet_im.dart';
import 'widgets/signature_sheet_im.dart';

class PreviewDocPageIM extends StatefulWidget {
  final DocModelIM doc;
  final bool isNew;

  const PreviewDocPageIM({super.key, required this.doc, this.isNew = true});

  @override
  State<PreviewDocPageIM> createState() => _PreviewDocPageIMState();
}

class _PreviewDocPageIMState extends State<PreviewDocPageIM> {
  late DocModelIM _doc;

  bool _loadingPreview = false;
  ui.Image? _previewImage;
  Object? _previewError;

  int _renderToken = 0;
  bool _renderInFlight = false;
  bool _pendingRender = false;
  Timer? _previewDebounce;

  bool _placingSignature = false;
  Offset _signaturePos = const Offset(0.5, 0.7);
  double _currentScale = 1.0;
  MemoryImage? _signatureImage;

  late bool _isSaved;

  static const double _pdfPageWidth = 595.276;
  static const double _pdfPageHeight = 841.89;

  static const double _pdfPadding = 32.0;
  static const double _baseSignatureWidth = 160;
  static const double _baseSignatureHeight = 80;

  @override
  void initState() {
    super.initState();
    _doc = widget.doc;
    _isSaved = !widget.isNew;
    _currentScale = _doc.signatureScale ?? 1.0;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 250), () {
        if (mounted) _updatePreview();
      });
    });
  }

  @override
  void dispose() {
    _previewDebounce?.cancel();
    final img = _previewImage;
    _previewImage = null;
    img?.dispose();
    super.dispose();
  }

  ClientModelIM? _findClient(List<ClientModelIM> clients, String? clientId) {
    if (clientId == null) return null;
    for (final c in clients) {
      if (c.id == clientId) return c;
    }
    return null;
  }

  Future<void> _persistIfSaved(DocModelIM updated) async {
    if (!_isSaved) return;

    final nowIso = DateTime.now().toIso8601String();
    final toSave = updated.copyWith(updatedAtIso: nowIso);

    try {
      await context.read<DocsCubitIM>().upsert(toSave);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
    }
  }

  Future<void> _applyDoc(
    DocModelIM updated, {
    bool persist = true,
    bool rerenderPreview = true,
  }) async {
    if (!mounted) return;
    setState(() => _doc = updated);

    if (persist) {
      await _persistIfSaved(updated);
    }
    if (rerenderPreview) {
      _schedulePreview();
    }
  }

  void _schedulePreview() {
    _previewDebounce?.cancel();
    _previewDebounce = Timer(const Duration(milliseconds: 650), () {
      if (mounted) _updatePreview();
    });
  }

  Future<void> _updatePreview() async {
    if (!mounted) return;

    if (_renderInFlight) {
      _pendingRender = true;
      return;
    }

    _renderInFlight = true;
    _pendingRender = false;
    final token = ++_renderToken;

    setState(() {
      _loadingPreview = true;
      _previewError = null;
    });

    try {
      final settings = context.read<SettingsCubitIM>().state;
      final profile = settings.profile;

      if (profile == null) {
        if (!mounted || token != _renderToken) return;
        setState(() {
          _loadingPreview = false;
          _previewError = 'Business profile is not set up';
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
        dpi: 90.0,
        timeout: const Duration(seconds: 30),
      );

      if (!mounted || token != _renderToken) {
        img.dispose();
        return;
      }

      final old = _previewImage;
      setState(() {
        _previewImage = img;
        _loadingPreview = false;
      });

      if (old != null && old != img) {
        Future.delayed(const Duration(milliseconds: 200), old.dispose);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingPreview = false;
        _previewError = e.toString();
      });
    } finally {
      _renderInFlight = false;
      if (_pendingRender && mounted) {
        _schedulePreview();
      }
    }
  }

  Future<void> _openEditPageWithReturn() async {
    final updatedDoc = await Navigator.push<DocModelIM>(
      context,
      MaterialPageRoute(
        builder: (_) => CreateDocPageIM(type: _doc.type, docToEdit: _doc),
      ),
    );

    if (updatedDoc == null || !mounted) return;

    setState(() {
      _doc = updatedDoc;
      _isSaved = true;
    });
    _schedulePreview();
  }

  Future<void> _openCustomization() async {
    final updated = await Navigator.push<DocModelIM>(
      context,
      MaterialPageRoute(builder: (_) => DocCustomizationPageIM(doc: _doc)),
    );
    if (updated == null) return;

    await _applyDoc(updated, persist: true, rerenderPreview: true);
  }

  Future<void> _openStatus() async {
    final status = await showCupertinoModalBottomSheet<DocStatusIM>(
      context: context,
      expand: false,
      backgroundColor: Colors.transparent,
      builder: (_) => DocStatusSheetIM(current: _doc.status),
    );
    if (status == null) return;

    final updated = _doc.copyWith(status: status);
    await _applyDoc(updated, persist: true, rerenderPreview: false);
  }

  Future<void> _openSignature() async {
    final b64 = await showCupertinoModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => SignatureSheetIM(initialBase64: _doc.signaturePngBase64),
    );
    if (b64 == null) return;

    final bytes = base64Decode(b64);

    if (!mounted) return;
    setState(() {
      _signatureImage = MemoryImage(bytes);

      _doc = _doc.copyWith(
        signaturePngBase64: b64,
        signatureX: null,
        signatureY: null,
        signatureScale: 1.0,
      );

      _signaturePos = const Offset(0.5, 0.8);
      _currentScale = 1.0;
      _placingSignature = true;
    });
  }

  Future<void> _confirmSignaturePosition() async {
    final updated = _doc.copyWith(
      signatureX: _signaturePos.dx,
      signatureY: _signaturePos.dy,
      signatureScale: _currentScale,
    );

    if (!mounted) return;
    setState(() {
      _doc = updated;
      _placingSignature = false;
    });

    await _persistIfSaved(updated);
    _schedulePreview();
  }

  Future<void> _print() async {
    final settings = context.read<SettingsCubitIM>().state;
    final profile = settings.profile;

    if (profile == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business profile is not set up')),
      );
      return;
    }

    final clients = context.read<ClientsCubitIM>().state.clients;
    final client = _findClient(clients, _doc.clientId);

    await Printing.layoutPdf(
      onLayout: (format) => PreviewRendererIM.buildPdfBytes(
        doc: _doc,
        business: profile,
        client: client,
        currency: settings.currencySymbol,

        format: PdfPageFormat(format.width, format.height),
        maxItemsForPreview: 0,
      ),
    );
  }

  Future<void> _share() async {
    if (kIsWeb || !(Platform.isIOS || Platform.isAndroid)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sharing available on iOS/Android')),
      );
      return;
    }

    final settings = context.read<SettingsCubitIM>().state;
    final profile = settings.profile;

    if (profile == null) {
      if (!mounted) return;
      setState(() {
        _previewError = 'Business profile is not set up';
        _loadingPreview = false;
      });
      return;
    }

    final clients = context.read<ClientsCubitIM>().state.clients;
    final client = _findClient(clients, _doc.clientId);

    final bytes = await PreviewRendererIM.buildPdfBytes(
      doc: _doc,
      business: profile,
      client: client,
      currency: settings.currencySymbol,
      format: PreviewRendererIM.a4NoMargin,
      maxItemsForPreview: 0,
      useIsolate: false,
    );

    await Printing.sharePdf(
      bytes: bytes,
      filename: '${_doc.type.name}_${_doc.number}.pdf',
    );
  }

  Future<void> _primaryAction() async {
    // Если документ новый (еще не сохранен)
    if (!_isSaved) {
      final docsCubit = context.read<DocsCubitIM>();
      final adapty = context.read<AdaptyCubitIM>();

      // Проверка: может ли юзер сохранить новый документ этого типа (лимит 1+1)
      final canSave = docsCubit.canCreateNew(_doc.type, adapty.state.isPremium);

      if (!canSave) {
        // Если лимит исчерпан — показываем пейволл
        await adapty.showPaywall();
        return;
      }

      try {
        final nowIso = DateTime.now().toIso8601String();
        final toSave = _doc.copyWith(updatedAtIso: nowIso);

        // Выполняем сохранение в базу (Hive)
        await docsCubit.upsert(toSave);

        if (!mounted) return;
        setState(() {
          _doc = toSave;
          _isSaved = true; // Теперь кнопка изменится на "Share"
        });
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Save failed: $e')));
      }
      return;
    }

    // Если документ уже сохранен — выполняем Share
    await _share();
  }

  String get _statusLabel => switch (_doc.status) {
    DocStatusIM.pending => 'Pending',
    DocStatusIM.unpaid => 'Unpaid',
    DocStatusIM.paid => 'Paid',
  };

  Color get _statusColor => switch (_doc.status) {
    DocStatusIM.pending => AppColorsIM.accentSecondary,
    DocStatusIM.unpaid => AppColorsIM.systemOne,
    DocStatusIM.paid => AppColorsIM.accentThird,
  };

  String _prettyDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[(d.month - 1).clamp(0, 11)]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final bottomBtnText = _isSaved
        ? 'Share'
        : 'Save ${_doc.type.title.toLowerCase()}';

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: MultiBlocListener(
        listeners: [
          BlocListener<SettingsCubitIM, SettingsStateIM>(
            listenWhen: (p, c) => p.profile == null && c.profile != null,
            listener: (_, __) => _schedulePreview(),
          ),
          BlocListener<ClientsCubitIM, ClientsStateIM>(
            listenWhen: (p, c) => p.clients.isEmpty && c.clients.isNotEmpty,
            listener: (_, __) => _schedulePreview(),
          ),
        ],
        child: Scaffold(
          backgroundColor: AppColorsIM.mainBackgroundOne,
          appBar: AppBar(
            backgroundColor: AppColorsIM.mainBackgroundOne,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(
              onPressed: () => Navigator.pop(context, _isSaved ? _doc : null),
              icon: Icon(
                Icons.arrow_back_ios_new,
                size: 20.sp,
                color: AppColorsIM.textPrimary,
              ),
            ),
            centerTitle: true,
            title: Text(
              'Preview',
              style: AppTypographyIM.headerS.c(AppColorsIM.textPrimary),
            ),
            actions: [
              IconButton(
                onPressed: _openStatus,
                icon: Image.asset(
                  'assets/icons/more.png',
                  width: 24.w,
                  height: 24.w,
                ),
              ),
              IconButton(
                onPressed: _openCustomization,
                icon: Image.asset(
                  'assets/icons/templates.png',
                  width: 24.w,
                  height: 24.w,
                ),
              ),
              SizedBox(width: 8.w),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Issued',
                            style: AppTypographyIM.bodyS.c(
                              AppColorsIM.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          _prettyDate(_doc.issued),
                          style: AppTypographyIM.bodyL.c(
                            AppColorsIM.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Status',
                            style: AppTypographyIM.bodyS.c(
                              AppColorsIM.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          _statusLabel,
                          style: AppTypographyIM.bodyL.c(_statusColor),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: AppColorsIM.tertiaryTertiaryTwo,
              ),
              SizedBox(height: 12.h),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    if (_previewError != null) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Preview failed:\n$_previewError',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _updatePreview,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (_previewImage == null) {
                      return const Center(child: CupertinoActivityIndicator());
                    }

                    final containerSize = constraints.biggest;
                    if (containerSize.width <= 0 || containerSize.height <= 0) {
                      return const Center(child: CupertinoActivityIndicator());
                    }

                    final fittedSizes = applyBoxFit(
                      BoxFit.contain,
                      const Size(_pdfPageWidth, _pdfPageHeight),
                      containerSize,
                    );

                    final renderRect = Alignment.center.inscribe(
                      fittedSizes.destination,
                      Offset.zero & containerSize,
                    );

                    return Stack(
                      children: [
                        Positioned.fill(
                          child: RawImage(
                            image: _previewImage,
                            fit: BoxFit.contain,
                          ),
                        ),
                        if (_loadingPreview)
                          const Positioned.fill(
                            child: IgnorePointer(
                              child: Center(
                                child: CupertinoActivityIndicator(),
                              ),
                            ),
                          ),
                        if (_placingSignature &&
                            _doc.signaturePngBase64 != null &&
                            _signatureImage != null) ...[
                          Positioned.fill(
                            child: ColoredBox(color: Colors.black26),
                          ),
                          _buildDraggableSignature(renderRect),
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: FloatingActionButton(
                              backgroundColor: AppColorsIM.accentPrimary,
                              onPressed: _confirmSignaturePosition,
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColorsIM.tertiaryTertiaryOne),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _BottomActionIM(
                            icon: 'assets/icons/signature.png',
                            label: 'Signature',
                            onTap: _openSignature,
                          ),
                          _BottomActionIM(
                            icon: 'assets/icons/print.png',
                            label: 'Print',
                            onTap: _print,
                          ),
                          _BottomActionIM(
                            icon: 'assets/icons/edit.png',
                            label: 'Edit',
                            onTap: _openEditPageWithReturn,
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      SizedBox(
                        height: 58.h,
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _primaryAction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColorsIM.accentPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          child: Text(
                            bottomBtnText,
                            style: AppTypographyIM.headerS.c(Colors.white),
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
      ),
    );
  }

  Widget _buildDraggableSignature(Rect renderRect) {
    final screenToPdfRatio = renderRect.width / _pdfPageWidth;
    final w = (_baseSignatureWidth * screenToPdfRatio) * _currentScale;
    final h = (_baseSignatureHeight * screenToPdfRatio) * _currentScale;

    final minRelX = _pdfPadding / _pdfPageWidth;
    final minRelY = _pdfPadding / _pdfPageHeight;
    final maxRelX = 1.0 - minRelX - (w / renderRect.width);
    final maxRelY = 1.0 - minRelY - (h / renderRect.height);

    final left = renderRect.left + (_signaturePos.dx * renderRect.width);
    final top = renderRect.top + (_signaturePos.dy * renderRect.height);

    const handleSize = 24.0;
    const offset = -handleSize / 2;

    return Positioned(
      left: left + offset,
      top: top + offset,
      child: SizedBox(
        width: w + handleSize,
        height: h + handleSize,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: handleSize / 2,
              top: handleSize / 2,
              child: GestureDetector(
                onPanUpdate: (d) {
                  setState(() {
                    final dx = _signaturePos.dx + d.delta.dx / renderRect.width;
                    final dy =
                        _signaturePos.dy + d.delta.dy / renderRect.height;

                    _signaturePos = Offset(
                      dx.clamp(minRelX, maxRelX),
                      dy.clamp(minRelY, maxRelY),
                    );
                  });
                },
                child: Container(
                  width: w,
                  height: h,
                  decoration: const BoxDecoration(color: Colors.transparent),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image(
                          image: _signatureImage!,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _DashedBorderPainter(
                            color: AppColorsIM.accentPrimary,
                            strokeWidth: 2,
                            dashPattern: const [6, 4],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _buildHandle(
              top: 0,
              left: 0,
              onDrag: (d) => _handleResize(d, renderRect, invert: true),
            ),
            _buildHandle(
              top: 0,
              right: 0,
              onDrag: (d) => _handleResize(d, renderRect),
            ),
            _buildHandle(
              bottom: 0,
              left: 0,
              onDrag: (d) => _handleResize(d, renderRect, invert: true),
            ),
            _buildHandle(
              bottom: 0,
              right: 0,
              onDrag: (d) => _handleResize(d, renderRect),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandle({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required void Function(Offset) onDrag,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: GestureDetector(
        onPanUpdate: (d) => onDrag(d.delta),
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColorsIM.accentPrimary, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleResize(Offset delta, Rect renderRect, {bool invert = false}) {
    var change = (delta.dx + delta.dy) / 2;
    if (invert) change = -change;

    setState(() {
      final scaleChange = change / 100.0;
      final newScale = (_currentScale + scaleChange).clamp(0.3, 3.0);

      final ratio = renderRect.width / _pdfPageWidth;
      final newW = (_baseSignatureWidth * ratio) * newScale;
      final newH = (_baseSignatureHeight * ratio) * newScale;

      final minRelX = _pdfPadding / _pdfPageWidth;
      final minRelY = _pdfPadding / _pdfPageHeight;

      final currentRight = _signaturePos.dx + (newW / renderRect.width);
      final currentBottom = _signaturePos.dy + (newH / renderRect.height);

      if (currentRight <= (1.0 - minRelX) && currentBottom <= (1.0 - minRelY)) {
        _currentScale = newScale;
      }
    });
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashPattern;

  _DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1,
    this.dashPattern = const [5, 3],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final dashPath = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        var len = dashPattern[0];
        if (distance + len > metric.length) {
          len = metric.length - distance;
        }
        dashPath.addPath(
          metric.extractPath(distance, distance + len),
          Offset.zero,
        );
        distance += dashPattern[0] + dashPattern[1];
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashPattern != dashPattern;
  }
}

class _BottomActionIM extends StatelessWidget {
  final String icon;
  final String label;
  final VoidCallback onTap;

  const _BottomActionIM({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                icon,
                width: 24.w,
                height: 24.w,
                color: AppColorsIM.textPrimary,
              ),
              SizedBox(width: 6.w),
              Text(
                label,
                style: AppTypographyIM.bodyL.c(AppColorsIM.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
