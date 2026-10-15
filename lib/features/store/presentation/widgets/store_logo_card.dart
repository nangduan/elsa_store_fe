import 'package:flutter/material.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../../domain/entities/store.dart';
import '../../domain/usecases/store_usecases.dart';

/// Ảnh đại diện (logo) cửa hàng: hiện ở trang cửa hàng và khung chat với khách. Chủ / quản lý đổi hoặc gỡ.
class StoreLogoCard extends StatelessWidget {
  const StoreLogoCard({super.key, required this.store, required this.canEdit, required this.onSaved});

  final Store store;
  final bool canEdit;
  final Future<void> Function(Store store) onSaved;

  bool get _hasImage => (store.imageUrl ?? '').isNotEmpty;

  Future<void> _change(BuildContext context) async {
    final picked = await getIt<ImageFilePicker>().pick(multiple: false);
    if (picked.isEmpty || !context.mounted) return;
    if (picked.first.tooLarge) {
      AppToast.error(context, 'Ảnh lớn hơn 5MB');
      return;
    }
    await _apply(context, picked.first, 'Đã đổi ảnh cửa hàng');
  }

  Future<void> _remove(BuildContext context) async {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Gỡ ảnh cửa hàng?',
      message: 'Trang cửa hàng sẽ hiện biểu tượng mặc định.',
      confirmLabel: 'Gỡ ảnh',
      destructive: true,
    );
    if (ok && context.mounted) await _apply(context, null, 'Đã gỡ ảnh cửa hàng');
  }

  Future<void> _apply(BuildContext context, PickedImage? image, String message) async {
    final result = await AppAction.run(
      context,
      () => runAction(() => getIt<UpdateStoreImage>()(image)),
      successMessage: message,
    );
    if (result.isSuccess) await onSaved(result.value!);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NetworkThumb(
            path: store.imageUrl,
            size: 64,
            radius: BorderRadius.circular(32),
            icon: Icons.storefront_outlined,
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Ảnh cửa hàng', style: AppTextStyles.subtitle),
                const Gap(AppSpacing.xxs),
                Text(
                  _hasImage ? 'Hiện ở trang cửa hàng và khung chat với khách.' : 'Chưa có ảnh — khách thấy biểu tượng mặc định.',
                  style: AppTextStyles.bodySmall.colored(AppColors.inkSecondary),
                ),
                if (canEdit)
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      TextButton.icon(
                        onPressed: () => _change(context),
                        icon: const Icon(Icons.photo_camera_outlined, size: 18),
                        label: Text(_hasImage ? 'Đổi ảnh' : 'Chọn ảnh'),
                      ),
                      if (_hasImage)
                        TextButton.icon(
                          onPressed: () => _remove(context),
                          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                          icon: const Icon(Icons.delete_outline_rounded, size: 18),
                          label: const Text('Gỡ ảnh'),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
