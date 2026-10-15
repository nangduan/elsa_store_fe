import 'package:flutter/material.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/style/style.dart';
import '../../domain/entities/store.dart';
import '../../domain/usecases/store_usecases.dart';

/// Tạm nghỉ bán (nghỉ lễ, Tết…): khách vẫn xem sản phẩm nhưng không đặt được đơn; bán tại quầy vẫn được. Chủ / quản lý
/// bật / tắt, nhân viên chỉ xem.
class StorePauseCard extends StatefulWidget {
  const StorePauseCard({super.key, required this.store, required this.canEdit, required this.onSaved});

  final Store store;
  final bool canEdit;
  final Future<void> Function(Store store) onSaved;

  @override
  State<StorePauseCard> createState() => _StorePauseCardState();
}

class _StorePauseCardState extends State<StorePauseCard> {
  late bool _paused = widget.store.paused;
  late final _note = TextEditingController(text: widget.store.pauseNote ?? '');
  bool _saving = false;

  bool get _dirty => _paused != widget.store.paused || (_paused && _note.text.trim() != (widget.store.pauseNote ?? ''));

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final store = await getIt<UpdateStorePause>()(paused: _paused, note: _note.text);
      await widget.onSaved(store);
      if (mounted) {
        AppToast.success(context, store.paused ? 'Cửa hàng đang tạm nghỉ' : 'Cửa hàng đã mở bán lại');
      }
    } catch (error) {
      if (mounted) AppToast.error(context, AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Tạm nghỉ bán', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xxs),
          Text(
            store.paused
                ? 'Đang tạm nghỉ${(store.pauseNote ?? '').isEmpty ? '' : ': ${store.pauseNote}'} — khách không đặt được đơn.'
                : 'Đang nhận đơn bình thường.',
            style: AppTextStyles.bodySmall.colored(store.paused ? AppColors.warning : AppColors.inkSecondary),
          ),
          if (widget.canEdit) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tạm nghỉ, không nhận đơn online'),
              subtitle: const Text('Khách vẫn xem được sản phẩm. Bán tại quầy không bị ảnh hưởng.'),
              value: _paused,
              onChanged: (value) => setState(() => _paused = value),
            ),
            if (_paused)
              AppTextField(
                label: 'Lời nhắn cho khách (không bắt buộc)',
                hint: 'Ví dụ: Nghỉ Tết đến 05/02',
                controller: _note,
                maxLength: 255,
                onChanged: (_) => setState(() {}),
              ),
            const Gap(AppSpacing.xs),
            AppButton.secondary(
              label: _paused ? 'Lưu tạm nghỉ' : 'Mở bán',
              icon: _paused ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
              loading: _saving,
              expand: true,
              onPressed: _dirty ? _save : null,
            ),
          ],
        ],
      ),
    );
  }
}
