import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:hive/hive.dart';

import 'package:invoice_maker/theme/app_colors_im.dart';
import 'package:invoice_maker/data/clients/model/client_model_im.dart';

class _ClientColorStoreIM {
  static const String boxName = 'client_colors';

  static const List<Color> _avatarPalette = <Color>[
    Color(0xFF4775FF),
    Color(0xFF00A55F),
    Color(0xFFFFB600),
    Color(0xFFFF6B6B),
    Color(0xFF9B59B6),
    Color(0xFF1ABC9C),
    Color(0xFF34495E),
    Color(0xFFE67E22),
    Color(0xFF2ECC71),
    Color(0xFF3498DB),
    Color(0xFFE74C3C),
    Color(0xFF8E44AD),
    Color(0xFF16A085),
    Color(0xFFF39C12),
    Color(0xFF2C3E50),
  ];

  static Box<int> get _box => Hive.box<int>(boxName);

  static int _ensureIndex(String clientId) {
    final existing = _box.get(clientId);
    if (existing != null) return existing;

    final idx = Random().nextInt(_avatarPalette.length);
    _box.put(clientId, idx);
    return idx;
  }

  static Color colorFor(String clientId) {
    final idx = _ensureIndex(clientId);
    return _avatarPalette[idx % _avatarPalette.length];
  }
}

String _initialsFromName(String name) {
  final s = name.trim();
  if (s.isEmpty) return 'C';

  final parts = s.split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();

  if (parts.length == 1) {
    final only = parts.first;
    final first = only.isNotEmpty ? only[0] : 'C';
    final second = only.length > 1 ? only[1] : '';
    return (first + second).toUpperCase();
  }

  final a = parts.first[0].toUpperCase();
  final b = parts.last[0].toUpperCase();
  return '$a$b';
}

class ClientsListIM extends StatelessWidget {
  final List<ClientModelIM> clients;

  final void Function(ClientModelIM) onMore;

  final void Function(ClientModelIM) onEdit;
  final void Function(ClientModelIM) onDelete;

  const ClientsListIM({
    super.key,
    required this.clients,
    required this.onMore,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.only(bottom: 110.h),
      itemCount: clients.length,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (_, i) {
        final c = clients[i];

        final name = c.name.trim().isEmpty ? 'Client' : c.name.trim();

        final email = c.email.trim();
        final phone = c.phone.trim();
        final subtitleText = email.isNotEmpty ? email : phone;

        final avatarColor = _ClientColorStoreIM.colorFor(c.id);
        final initials = _initialsFromName(name);

        final card = Container(
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 16.h),
          decoration: BoxDecoration(
            color: AppColorsIM.tertiaryTertiaryThird,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            children: [
              InitialsAvatarIM(initials: initials, bgColor: avatarColor),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColorsIM.textPrimary,
                        fontSize: 16.sp,
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w600,
                        height: 1.50,
                      ),
                    ),
                    SizedBox(height: 4.h),

                    if (subtitleText.isNotEmpty)
                      Text(
                        subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColorsIM.textSecondary,
                          fontSize: 14.sp,
                          fontFamily: 'Roboto',
                          fontWeight: FontWeight.w400,
                          height: 1.43,
                        ),
                      ),
                  ],
                ),
              ),

              MoreCircleButtonIM(
                onTap: () => onMore(c),
                borderColor: AppColorsIM.textSecondary.withOpacity(0.45),
                dotColor: AppColorsIM.textSecondary.withOpacity(0.8),
              ),
            ],
          ),
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Slidable(
            key: ValueKey(c.id),

            startActionPane: ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.28,
              children: [
                SlidableAction(
                  onPressed: (_) => onEdit(c),
                  backgroundColor: AppColorsIM.accentPrimary,
                  foregroundColor: Colors.white,
                  icon: Icons.edit,
                  label: 'Edit',
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ],
            ),

            endActionPane: ActionPane(
              motion: const DrawerMotion(),
              extentRatio: 0.28,
              children: [
                SlidableAction(
                  onPressed: (_) => onDelete(c),
                  backgroundColor: AppColorsIM.systemOne,
                  foregroundColor: Colors.white,
                  icon: Icons.delete,
                  label: 'Delete',
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ],
            ),

            child: card,
          ),
        );
      },
    );
  }
}

class InitialsAvatarIM extends StatelessWidget {
  final String initials;
  final Color bgColor;

  const InitialsAvatarIM({
    super.key,
    required this.initials,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.w,
      height: 44.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Text(
        initials.isEmpty ? 'C' : initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18.sp,
          fontFamily: 'Roboto',
          fontWeight: FontWeight.w500,
          height: 1.56,
        ),
      ),
    );
  }
}

class MoreCircleButtonIM extends StatelessWidget {
  final VoidCallback onTap;
  final Color borderColor;
  final Color dotColor;

  const MoreCircleButtonIM({
    super.key,
    required this.onTap,
    required this.borderColor,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 24.w,
          height: 24.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 2.w),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _DotIM(color: dotColor),
              SizedBox(width: 4.w),
              _DotIM(color: dotColor),
              SizedBox(width: 4.w),
              _DotIM(color: dotColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _DotIM extends StatelessWidget {
  final Color color;
  const _DotIM({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 2.w,
      height: 2.w,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
