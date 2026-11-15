import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/style/style.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/datasources/order_api.dart';
import '../../data/models/order_response.dart';

/// Ghi / sửa / xoá (trống) ghi chú nội bộ của đơn — `PUT /orders/{id}/internal-note`.
@injectable
class UpdateInternalNote {
  const UpdateInternalNote(this._api);

  final OrderApi _api;

  Future<OrderResponse> call(int orderId, String? note) async =>
      (await _api.updateInternalNote(orderId, {'note': note})).parse(OrderResponse.fromJson);
}

/// Thẻ "Ghi chú nội bộ" ở chi tiết đơn phía cửa hàng (khách không thấy): nội dung, người ghi, lúc ghi, nút sửa.
class InternalNoteCard extends StatelessWidget {
  const InternalNoteCard({super.key, required this.order, this.onEdit});

  final OrderResponse order;

  /// null = chỉ xem (ADMIN).
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final note = order.internalNote;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.sticky_note_2_outlined, size: 20, color: AppColors.warning),
              const Gap(AppSpacing.xs),
              Expanded(child: Text('Ghi chú nội bộ', style: AppTextStyles.bodyStrong)),
              if (onEdit != null)
                TextButton(onPressed: onEdit, child: Text(note == null ? 'Thêm' : 'Sửa')),
            ],
          ),
          if (note == null)
            Text('Chỉ người của cửa hàng thấy — ví dụ khách hẹn giờ giao, đã gọi xác nhận.', style: AppTextStyles.caption)
          else ...[
            Text(note, style: AppTextStyles.bodySmall),
            if (order.internalNoteBy != null || order.internalNoteAt != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xxs),
                child: Text(
                  [
                    if (order.internalNoteBy != null) order.internalNoteBy!,
                    if (order.internalNoteAt != null) Fmt.dateTime(order.internalNoteAt),
                  ].join(' · '),
                  style: AppTextStyles.caption,
                ),
              ),
          ],
        ],
      ),
    );
  }

  /// Sheet nhập ghi chú; trả chuỗi đã nhập ('' = xoá), null khi đóng.
  static Future<String?> edit(BuildContext context, String? current) => AppDialogs.sheet<String>(
        context,
        title: 'Ghi chú nội bộ',
        builder: (_) => _NoteForm(initial: current ?? ''),
      );
}

class _NoteForm extends StatefulWidget {
  const _NoteForm({required this.initial});

  final String initial;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Ghi chú (khách không thấy)',
          controller: _text,
          maxLines: 4,
          maxLength: 1000,
          autofocus: true,
        ),
        const Gap(AppSpacing.sm),
        AppButton(
          label: 'Lưu ghi chú',
          icon: Icons.check_rounded,
          expand: true,
          onPressed: () => Navigator.of(context).pop(_text.text.trim()),
        ),
        if (widget.initial.isNotEmpty)
          AppButton.text(label: 'Xoá ghi chú', onPressed: () => Navigator.of(context).pop('')),
      ],
    );
  }
}
