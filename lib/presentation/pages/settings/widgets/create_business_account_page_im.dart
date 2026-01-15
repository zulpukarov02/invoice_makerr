import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:image_picker/image_picker.dart';

import 'package:invoice_maker/presentation/components/fields_im.dart';
import 'package:invoice_maker/presentation/pages/bottomnavbar/bottomnavbar_im.dart';
import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/theme/app_typography_im.dart';

class CreateBusinessAccountPageIM extends StatefulWidget {
  const CreateBusinessAccountPageIM({super.key});

  @override
  State<CreateBusinessAccountPageIM> createState() =>
      _CreateBusinessAccountPageIMState();
}

class _CreateBusinessAccountPageIMState
    extends State<CreateBusinessAccountPageIM> {
  static const String _settingsBoxName = 'settings';
  static const String _logoKey = 'business_logo';

  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _addressC = TextEditingController();
  final _websiteC = TextEditingController();

  Uint8List? _logoBytes;

  bool get _canSave => _nameC.text.trim().isNotEmpty;

  Box get _box => Hive.box(_settingsBoxName);

  @override
  void initState() {
    super.initState();

    final p = context.read<SettingsCubitIM>().state.profile;
    _nameC.text = p.name;
    _emailC.text = p.email;
    _phoneC.text = p.phone;
    _addressC.text = p.address;
    _websiteC.text = p.website;

    final stored = _box.get(_logoKey);
    if (stored is Uint8List && stored.isNotEmpty) {
      _logoBytes = stored;
    }

    _nameC.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _addressC.dispose();
    _websiteC.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (x == null) return;

    final bytes = await x.readAsBytes();
    if (!mounted) return;

    await _box.put(_logoKey, bytes);

    setState(() => _logoBytes = bytes);
  }

  Future<void> _save() async {
    if (!_canSave) return;

    final cubit = context.read<SettingsCubitIM>();
    final current = cubit.state.profile;

    final updated = current.copyWith(
      name: _nameC.text.trim(),
      email: _emailC.text.trim(),
      phone: _phoneC.text.trim(),
      address: _addressC.text.trim(),
      website: _websiteC.text.trim(),
    );

    if (_logoBytes != null && _logoBytes!.isNotEmpty) {
      await _box.put(_logoKey, _logoBytes);
    }

    await cubit.saveProfile(updated);

    if (!mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const BottomRootIM()));
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColorsIM.mainBackgroundOne,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Business info',
                    style: AppTypographyIM.headerL.c(AppColorsIM.textPrimary),
                  ),
                  (isTablet ? 10 : 26).verticalSpace,
                  Center(
                    child: _AvatarPickerIM(
                      bytes: _logoBytes,
                      onTap: _pickLogo,
                      isTablet: isTablet,
                    ),
                  ),
                  (isTablet ? 5 : 10).verticalSpace,
                  _LabelIM('Name'),
                  TextFieldIM(
                    controller: _nameC,
                    hint: 'Full name',
                    showClear: _nameC.text.trim().isNotEmpty,
                    onClear: () => _nameC.clear(),
                    textInputAction: TextInputAction.next,
                  ),

                  (isTablet ? 5 : 10).verticalSpace,

                  _LabelIM('Contacts'),
                  TextFieldIM(
                    controller: _emailC,
                    hint: 'Email',
                    textInputAction: TextInputAction.next,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  SizedBox(height: 8.h),
                  TextFieldIM(
                    controller: _phoneC,
                    hint: 'Number',
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(height: 8.h),
                  TextFieldIM(
                    controller: _addressC,
                    hint: 'Address',
                    textInputAction: TextInputAction.next,
                  ),
                  SizedBox(height: 8.h),
                  TextFieldIM(
                    controller: _websiteC,
                    hint: 'Link to website',
                    textInputAction: TextInputAction.done,
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: Container(
          color: AppColorsIM.mainBackgroundOne,
          padding: EdgeInsets.fromLTRB(16.w, isTablet ? 0 : 8.h, 16.w, 18.h),
          child: SizedBox(
            height: 58.h,
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _canSave ? _save : null,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColorsIM.accentPrimary,
                disabledBackgroundColor: AppColorsIM.textSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Text(
                'Save',
                style: AppTypographyIM.headerS.c(AppColorsIM.mainBackgroundOne),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarPickerIM extends StatelessWidget {
  final Uint8List? bytes;
  final VoidCallback onTap;
  final bool isTablet;

  const _AvatarPickerIM({
    required this.bytes,
    required this.onTap,
    required this.isTablet,
  });

  @override
  Widget build(BuildContext context) {
    final size = isTablet ? 154.0 : 154.w;
    final inset = isTablet ? 14.0 : 14.w;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: _DashedCirclePainterIM(
                color: AppColorsIM.tertiaryTertiaryThird,
                strokeWidth: 4,
                dashLength: 12,
                gapLength: 12,
              ),
            ),
            ClipOval(
              child: Container(
                width: size - inset,
                height: size - inset,
                color: Colors.white,
                child: bytes == null
                    ? Center(
                        child: Image.asset(
                          'assets/icons/add_photo.png',
                          width: isTablet ? 50 : 60.w,
                        ),
                      )
                    : Image.memory(bytes!, fit: BoxFit.cover),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedCirclePainterIM extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;
  _DashedCirclePainterIM({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final radius = (size.shortestSide / 2) - strokeWidth;
    final center = Offset(size.width / 2, size.height / 2);
    final circumference = 2 * 3.141592653589793 * radius;
    final dashCount = (circumference / (dashLength + gapLength)).floor();
    final sweep = (dashLength / circumference) * 2 * 3.141592653589793;
    final gap = (gapLength / circumference) * 2 * 3.141592653589793;
    var start = -3.141592653589793 / 2;
    for (int i = 0; i < dashCount; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainterIM old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.dashLength != dashLength ||
      old.gapLength != gapLength;
}

class _LabelIM extends StatelessWidget {
  final String text;
  const _LabelIM(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Text(
        text,
        style: AppTypographyIM.bodyS.c(AppColorsIM.textSecondary),
      ),
    );
  }
}
