import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'im_bottom_sheet_shell.dart';

enum ClientSheetModeIM { create, edit }

class AddEditClientSheetIM extends StatefulWidget {
  final ClientSheetModeIM mode;
  final Map<String, dynamic>? initial;

  const AddEditClientSheetIM({super.key, required this.mode, this.initial});

  @override
  State<AddEditClientSheetIM> createState() => _AddEditClientSheetIMState();
}

class _AddEditClientSheetIMState extends State<AddEditClientSheetIM> {
  late final TextEditingController nameC;
  late final TextEditingController emailC;
  late final TextEditingController phoneC;
  late final TextEditingController addressC;

  @override
  void initState() {
    super.initState();
    nameC = TextEditingController(text: widget.initial?['name'] ?? '')
      ..addListener(_refresh);
    emailC = TextEditingController(text: widget.initial?['email'] ?? '')
      ..addListener(_refresh);
    phoneC = TextEditingController(text: widget.initial?['phone'] ?? '')
      ..addListener(_refresh);
    addressC = TextEditingController(text: widget.initial?['address'] ?? '')
      ..addListener(_refresh);
  }

  void _refresh() => setState(() {});
  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> _pickContact() async {
    final allowed = await FlutterContacts.requestPermission();
    if (!allowed) return;
    final contact = await FlutterContacts.openExternalPick();
    if (contact == null) return;

    final fullName = [
      contact.name.first,
      contact.name.middle,
      contact.name.last,
    ].where((e) => e.isNotEmpty).join(' ').trim();

    if (fullName.isNotEmpty) nameC.text = fullName;
    final phone = contact.phones.isNotEmpty ? contact.phones.first.number : '';
    if (phone.trim().isNotEmpty) phoneC.text = phone.trim();
    final email = contact.emails.isNotEmpty ? contact.emails.first.address : '';
    if (email.trim().isNotEmpty) emailC.text = email.trim();
  }

  @override
  void dispose() {
    nameC.dispose();
    emailC.dispose();
    phoneC.dispose();
    addressC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSave = nameC.text.trim().isNotEmpty;

    return IMBottomSheetShell(
      topRadius: 28.r,
      useKeyboardInset: true,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h),
            Container(
              width: 36.w,
              height: 5.h,
              decoration: BoxDecoration(
                color: const Color(0x66535353),
                borderRadius: BorderRadius.circular(2.5.r),
              ),
            ),
            SizedBox(height: 12.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.mode == ClientSheetModeIM.create
                          ? 'Create new client'
                          : 'Edit client',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 24.sp,
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w700,
                        height: 1.33,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      size: 24.sp,
                      color: const Color(0xFFA1A7BA),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  _LabelIM('Client name'),
                  _FieldIM(
                    keyboardType: TextInputType.text,
                    controller: nameC,
                    hint: 'Name (required)',
                  ),
                  SizedBox(height: 12.h),
                  _LabelIM('Contacts'),
                  _FieldIM(
                    keyboardType: TextInputType.emailAddress,
                    controller: emailC,
                    hint: 'Email',
                  ),
                  SizedBox(height: 8.h),
                  _FieldIM(
                    controller: phoneC,
                    hint: 'Phone number',
                    keyboardType: TextInputType.phone,
                  ),
                  SizedBox(height: 8.h),
                  _FieldIM(
                    controller: addressC,
                    hint: 'Address',
                    keyboardType: TextInputType.streetAddress,
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                children: [
                  SizedBox(
                    height: 58.h,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: canSave
                          ? () {
                              final initial = widget.initial;
                              final id =
                                  (initial?['id'] as String?) ?? _newId();
                              final data = <String, dynamic>{
                                'id': id,
                                'name': nameC.text.trim(),
                                'email': emailC.text.trim(),
                                'phone': phoneC.text.trim(),
                                'address': addressC.text.trim(),
                                'updatedAt': DateTime.now().toIso8601String(),
                                'createdAt':
                                    (initial?['createdAt'] as String?) ??
                                    DateTime.now().toIso8601String(),
                              };
                              Navigator.pop<Map<String, dynamic>>(
                                context,
                                data,
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canSave
                            ? const Color(0xFF4775FF)
                            : const Color(0xFFA1A7BA),
                        disabledBackgroundColor: const Color(0xFFA1A7BA),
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
                          fontWeight: FontWeight.w500,
                          height: 1.56,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  SizedBox(
                    height: 58.h,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _pickContact,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF9F8F8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100.r),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.badge_outlined,
                            size: 24.sp,
                            color: const Color(0xFF4775FF),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Choose from contacts',
                            style: TextStyle(
                              color: const Color(0xFF4775FF),
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w500,
                              height: 1.56,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
          ],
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
      padding: EdgeInsets.only(left: 16.w, bottom: 4.h),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            color: const Color(0xFFA1A7BA),
            fontSize: 14.sp,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w400,
            height: 1.43,
          ),
        ),
      ),
    );
  }
}

class _FieldIM extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;

  const _FieldIM({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44.h,
      padding: EdgeInsets.only(left: 12.w, right: 4.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F8F8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: TextStyle(
                color: Colors.black,
                fontSize: 14.sp,
                fontFamily: 'Roboto',
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  color: const Color(0xFFA1A7BA),
                  fontSize: 14.sp,
                ),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            IconButton(
              onPressed: controller.clear,
              icon: Icon(
                Icons.close,
                size: 20.sp,
                color: const Color(0xFFA1A7BA),
              ),
            ),
        ],
      ),
    );
  }
}
