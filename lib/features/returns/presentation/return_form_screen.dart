import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/utils/formatters.dart';
import '../../orders/data/models/order_item_response.dart';
import '../../orders/data/models/order_response.dart';
import '../domain/return_request.dart';

/// Khách chọn món muốn trả (và số lượng), lý do, mô tả thêm rồi gửi yêu cầu. Gửi xong mở màn chi tiết yêu cầu.
@RoutePage()
class ReturnFormScreen extends StatefulWidget {
  const ReturnFormScreen({super.key, required this.order});

  final OrderResponse order;

  static const reasons = [
    'Sản phẩm lỗi / hư hỏng',
    'Không đúng mô tả',
    'Sai kích cỡ hoặc màu',
    'Giao thiếu / nhầm sản phẩm',
    'Không còn nhu cầu',
  ];

  @override
  State<ReturnFormScreen> createState() => _ReturnFormScreenState();
}

class _ReturnFormScreenState extends State<ReturnFormScreen> {
  /// Số lượng muốn trả theo id biến thể; không có = không chọn món đó.
  final Map<int, int> _picked = {};
  String? _reason;
  bool _otherReason = false;
  final _customReason = TextEditingController();
  final _note = TextEditingController();
  bool _sending = false;

  List<OrderItemResponse> get _items =>
      widget.order.items.where((i) => i.productVariantId != null && (i.quantity ?? 0) > 0).toList();

  String? get _reasonText {
    if (_otherReason) {
      final text = _customReason.text.trim();
      return text.isEmpty ? null : text;
    }
    return _reason;
  }

  bool get _ready => _picked.isNotEmpty && _reasonText != null && !_sending;

  @override
  void dispose() {
    _customReason.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_ready) return;
    setState(() => _sending = true);
    final result = await AppAction.run(
      context,
      () => runAction(() => getIt<ReturnRepository>().create(
            orderId: widget.order.id!,
            items: [
              for (final entry in _picked.entries) (productVariantId: entry.key, quantity: entry.value),
            ],
            reason: _reasonText!,
            note: _note.text,
          )),
      successMessage: 'Đã gửi yêu cầu trả hàng',
    );
    if (!mounted) return;
    setState(() => _sending = false);
    final created = result.value;
    if (created != null) {
      await context.router.replace(ReturnDetailRoute(id: created.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadline = widget.order.returnDeadline;
    return AppPage(
      title: 'Yêu cầu trả hàng',
      subtitle: 'Đơn ${widget.order.code ?? '#${widget.order.id}'}',
      body: ListView(
        padding: AppSpacing.page,
        children: [
          NoticeBanner(
            text: [
              if (deadline != null) 'Hạn gửi yêu cầu: ${Fmt.dateTime(deadline)}.',
              'Tiền hoàn tính theo giá bạn đã trả cho sản phẩm (đã trừ giảm giá), không gồm phí giao. '
                  'Cửa hàng sẽ hướng dẫn gửi hàng sau khi duyệt.',
            ].join(' '),
            icon: Icons.assignment_return_outlined,
          ),
          const Gap(AppSpacing.md),
          Text('Chọn sản phẩm muốn trả', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          for (final item in _items) ...[
            _PickRow(
              item: item,
              quantity: _picked[item.productVariantId!],
              onChanged: (quantity) => setState(() {
                if (quantity == null) {
                  _picked.remove(item.productVariantId!);
                } else {
                  _picked[item.productVariantId!] = quantity;
                }
              }),
            ),
            const Gap(AppSpacing.xs),
          ],
          const Gap(AppSpacing.sm),
          Text('Lý do', style: AppTextStyles.subtitle),
          const Gap(AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final reason in ReturnFormScreen.reasons)
                ChoiceChip(
                  label: Text(reason),
                  selected: !_otherReason && _reason == reason,
                  onSelected: (_) => setState(() {
                    _otherReason = false;
                    _reason = reason;
                  }),
                ),
              ChoiceChip(
                label: const Text('Lý do khác'),
                selected: _otherReason,
                onSelected: (_) => setState(() => _otherReason = true),
              ),
            ],
          ),
          if (_otherReason) ...[
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Lý do',
              controller: _customReason,
              maxLength: 255,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const Gap(AppSpacing.sm),
          AppTextField(
            label: 'Mô tả thêm (không bắt buộc)',
            hint: 'Tình trạng sản phẩm, lỗi gặp phải…',
            controller: _note,
            maxLines: 3,
            maxLength: 1000,
          ),
          const Gap(AppSpacing.md),
          AppButton(
            label: 'Gửi yêu cầu trả hàng',
            icon: Icons.send_rounded,
            loading: _sending,
            expand: true,
            onPressed: _ready ? _submit : null,
          ),
          const Gap(AppSpacing.lg),
        ],
      ),
    );
  }
}

/// Một món của đơn: chạm để chọn / bỏ chọn, chọn rồi thì chỉnh số lượng (tối đa số đã mua).
class _PickRow extends StatelessWidget {
  const _PickRow({required this.item, required this.quantity, required this.onChanged});

  final OrderItemResponse item;

  /// `null` = chưa chọn.
  final int? quantity;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final bought = item.quantity ?? 0;
    final selected = quantity != null;
    return AppCard(
      onTap: () => onChanged(selected ? null : 1),
      color: selected ? AppColors.primarySoft.withValues(alpha: 0.5) : null,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Checkbox(value: selected, onChanged: (v) => onChanged(v == true ? 1 : null)),
          NetworkThumb(path: item.pathImage, size: 48),
          const Gap(AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName ?? '-', style: AppTextStyles.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                Text(
                  [if (item.options != null) item.options!, 'Đã mua $bought'].join(' · '),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          if (selected)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Bớt',
                  visualDensity: VisualDensity.compact,
                  onPressed: quantity! > 1 ? () => onChanged(quantity! - 1) : null,
                  icon: const Icon(Icons.remove_rounded),
                ),
                Text('$quantity', style: AppTextStyles.bodyStrong),
                IconButton(
                  tooltip: 'Thêm',
                  visualDensity: VisualDensity.compact,
                  onPressed: quantity! < bought ? () => onChanged(quantity! + 1) : null,
                  icon: const Icon(Icons.add_rounded),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
