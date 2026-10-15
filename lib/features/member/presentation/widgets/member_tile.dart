import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/enums/app_enums.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/member.dart';

/// Một tài khoản trong danh sách: ảnh chữ cái, tên, vai trò, trạng thái khoá và menu thao tác.
class MemberTile extends StatelessWidget {
  const MemberTile({
    super.key,
    required this.member,
    this.onToggleEnabled,
    this.onDelete,
  });

  final Member member;

  /// Khoá / mở tài khoản; `null` = không có quyền thao tác.
  final VoidCallback? onToggleEnabled;
  final VoidCallback? onDelete;

  static StatusTone toneOf(Role role) => switch (role) {
        Role.admin => StatusTone.danger,
        Role.storeOwner => StatusTone.brand,
        Role.storeManager => StatusTone.info,
        Role.staff => StatusTone.success,
        _ => StatusTone.neutral,
      };

  @override
  Widget build(BuildContext context) {
    final hasMenu = onToggleEnabled != null || onDelete != null;
    final contact = [
      member.username,
      if ((member.phone ?? '').isNotEmpty) member.phone!,
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: member.enabled ? AppColors.primarySoft : AppColors.surfaceSunk,
            child: Text(
              Fmt.initials(member.displayName),
              style: AppTextStyles.bodyStrong.colored(
                member.enabled ? AppColors.primary : AppColors.inkTertiary,
              ),
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Opacity(
              opacity: member.enabled ? 1 : 0.55,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member.displayName,
                    style: AppTextStyles.bodyStrong,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Gap(2),
                  Text(contact, style: AppTextStyles.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if ((member.storeName ?? '').isNotEmpty)
                    Text(member.storeName!, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const Gap(6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusBadge(label: member.role.label, tone: toneOf(member.role)),
                      if (!member.enabled)
                        const StatusBadge(label: 'Đã khoá', tone: StatusTone.danger, icon: Icons.lock_outline_rounded),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (hasMenu)
            PopupMenuButton<String>(
              tooltip: 'Thao tác',
              onSelected: (value) => value == 'toggle' ? onToggleEnabled?.call() : onDelete?.call(),
              itemBuilder: (_) => [
                if (onToggleEnabled != null)
                  PopupMenuItem(
                    value: 'toggle',
                    child: Text(member.enabled ? 'Khoá tài khoản' : 'Mở khoá'),
                  ),
                if (onDelete != null) const PopupMenuItem(value: 'delete', child: Text('Xoá')),
              ],
            ),
        ],
      ),
    );
  }
}
