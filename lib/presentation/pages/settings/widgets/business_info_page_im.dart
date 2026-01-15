import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:invoice_maker/presentation/components/fields_im.dart';

import 'package:invoice_maker/presentation/cubit/settings/settings_cubit_im.dart';
import 'package:invoice_maker/presentation/pages/bottomnavbar/bottomnavbar_im.dart';
import 'package:invoice_maker/theme/app_colors_im.dart';

class BusinessInfoPageIM extends StatefulWidget {
  const BusinessInfoPageIM({super.key, this.isOnboarding = false});
  final bool isOnboarding;

  @override
  State<BusinessInfoPageIM> createState() => _BusinessInfoPageIMState();
}

class _BusinessInfoPageIMState extends State<BusinessInfoPageIM> {
  static const _boxName = 'settings';
  static const _logoKey = 'business_logo';

  int _tab = 0;

  final _nameC = TextEditingController();
  final _emailC = TextEditingController();
  final _phoneC = TextEditingController();
  final _addressC = TextEditingController();
  final _websiteC = TextEditingController();

  final _bankC = TextEditingController();
  final _swiftC = TextEditingController();
  final _ibanC = TextEditingController();
  final _vatC = TextEditingController();

  Box get _box => Hive.box(_boxName);

  @override
  void initState() {
    super.initState();
    final p = context.read<SettingsCubitIM>().state.profile;

    _nameC.text = p.name;
    _emailC.text = p.email;
    _phoneC.text = p.phone;
    _addressC.text = p.address;
    _websiteC.text = p.website;

    _bankC.text = p.bankName;
    _swiftC.text = p.swift;
    _ibanC.text = p.iban;
    _vatC.text = p.vat;
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );
    if (x == null) return;

    final bytes = await x.readAsBytes();
    await _box.put(_logoKey, bytes);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _save() async {
    final cubit = context.read<SettingsCubitIM>();

    final current = cubit.state.profile;
    final updated = current.copyWith(
      name: _nameC.text.trim(),
      email: _emailC.text.trim(),
      phone: _phoneC.text.trim(),
      address: _addressC.text.trim(),
      website: _websiteC.text.trim(),
      bankName: _bankC.text.trim(),
      swift: _swiftC.text.trim(),
      iban: _ibanC.text.trim(),
      vat: _vatC.text.trim(),
    );

    await cubit.saveProfile(updated);

    if (!mounted) return;

    if (widget.isOnboarding) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const BottomRootIM()),
      );
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Saved ✅')));
  }

  @override
  void dispose() {
    _nameC.dispose();
    _emailC.dispose();
    _phoneC.dispose();
    _addressC.dispose();
    _websiteC.dispose();
    _bankC.dispose();
    _swiftC.dispose();
    _ibanC.dispose();
    _vatC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: AppColorsIM.mainBackgroundOne,
        appBar: AppBar(
          backgroundColor: AppColorsIM.mainBackgroundOne,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20.sp,
              color: AppColorsIM.textPrimary,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          centerTitle: true,
          title: _SegmentedIM(
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              ListView(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 120.h),
                children: [
                  _AvatarIM(onEdit: _pickLogo, box: _box),
                  SizedBox(height: 16.h),

                  if (_tab == 0) ...[
                    _LabelIM('Name'),
                    TextFieldIM(controller: _nameC, hint: 'Full name'),

                    SizedBox(height: 16.h),
                    _LabelIM('Contacts'),
                    TextFieldIM(controller: _emailC, hint: 'Email'),
                    SizedBox(height: 8.h),
                    TextFieldIM(
                      controller: _phoneC,
                      hint: 'Number',
                      numbersOnly: true,
                    ),
                    SizedBox(height: 8.h),
                    TextFieldIM(controller: _addressC, hint: 'Address'),
                    SizedBox(height: 8.h),
                    TextFieldIM(controller: _websiteC, hint: 'Link to website'),
                  ] else ...[
                    _LabelIM('Bank'),
                    TextFieldIM(controller: _bankC, hint: 'Bank name'),

                    SizedBox(height: 16.h),
                    _LabelIM('Swift'),
                    TextFieldIM(controller: _swiftC, hint: 'Swift code'),

                    SizedBox(height: 16.h),
                    _LabelIM('IBAN'),
                    TextFieldIM(controller: _ibanC, hint: 'IBAN'),

                    SizedBox(height: 16.h),
                    _LabelIM('Vat'),
                    TextFieldIM(controller: _vatC, hint: 'Vat'),
                  ],
                ],
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
          decoration: BoxDecoration(
            color: AppColorsIM.mainBackgroundOne,
            border: Border(
              top: BorderSide(
                color: AppColorsIM.tertiaryTertiaryThird,
                width: 1,
              ),
            ),
          ),
          child: SizedBox(
            height: 58.h,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColorsIM.accentPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save',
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
    );
  }
}

class _AvatarIM extends StatelessWidget {
  static const _logoKey = 'business_logo';

  final VoidCallback onEdit;
  final Box box;

  const _AvatarIM({required this.onEdit, required this.box});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 164.w,
        height: 164.w,
        child: Stack(
          children: [
            ClipOval(
              child: ValueListenableBuilder(
                valueListenable: box.listenable(keys: const [_logoKey]),
                builder: (context, _, __) {
                  final bytes = box.get(_logoKey);
                  final hasBytes = bytes is Uint8List && bytes.isNotEmpty;

                  return Container(
                    width: 164.w,
                    height: 164.w,
                    color: AppColorsIM.tertiaryTertiaryThird,
                    child: hasBytes
                        ? Image.memory(bytes, fit: BoxFit.cover)
                        : Image.asset(
                            'assets/images/account.logo.png',
                            fit: BoxFit.cover,
                          ),
                  );
                },
              ),
            ),
            Positioned(
              right: 10.w,
              bottom: 10.w,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onEdit,
                child: Container(
                  width: 32.w,
                  height: 32.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(44.r),
                    border: Border.all(
                      color: AppColorsIM.tertiaryTertiaryThird,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.edit,
                    size: 18.sp,
                    color: AppColorsIM.accentPrimary,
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

class _SegmentedIM extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;
  const _SegmentedIM({required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.r, vertical: 8.r),
      decoration: BoxDecoration(
        color: AppColorsIM.tertiaryTertiaryOne,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segBtn(
            'Business data',
            active: index == 0,
            onTap: () => onChanged(0),
          ),
          _segBtn(
            'Payment info',
            active: index == 1,
            onTap: () => onChanged(1),
          ),
        ],
      ),
    );
  }

  Widget _segBtn(
    String text, {
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: active ? AppColorsIM.tertiaryTertiaryTwo : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: active
                ? AppColorsIM.accentPrimary
                : AppColorsIM.textSecondary,
            fontSize: 16.sp,
            fontFamily: 'Roboto',
            fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            height: 1.50,
          ),
        ),
      ),
    );
  }
}

class _LabelIM extends StatelessWidget {
  final String text;
  const _LabelIM(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        text,
        style: TextStyle(
          color: AppColorsIM.textSecondary,
          fontSize: 14.sp,
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w400,
          height: 1.43,
        ),
      ),
    );
  }
}
