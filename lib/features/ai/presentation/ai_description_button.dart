import 'package:flutter/material.dart';

import '../../../core/di/injector.dart';
import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../domain/usecases/ai_usecases.dart';

/// Thông tin sản phẩm đang nhập trong form, đọc lúc bấm nút.
typedef ProductDescriptionInput = ({String name, int? categoryId, int? productId, double? price});

/// "Viết mô tả bằng AI" dưới ô mô tả: chữ đang có trong ô được gửi làm gợi ý, bản nháp thay vào ô để người bán đọc, sửa
/// rồi mới lưu; "Hoàn tác" trả lại chữ cũ. Máy chủ chưa bật AI thì nhận mẫu soạn sẵn từ thông tin đã nhập. Lời báo hiện
/// ngay dưới nút (form nằm trong bottom sheet nên SnackBar sẽ bị che).
class AiDescriptionButton extends StatefulWidget {
  const AiDescriptionButton({super.key, required this.controller, required this.input});

  final TextEditingController controller;
  final ProductDescriptionInput Function() input;

  @override
  State<AiDescriptionButton> createState() => _AiDescriptionButtonState();
}

class _AiDescriptionButtonState extends State<AiDescriptionButton> {
  bool _loading = false;
  String? _previous;
  String? _message;
  bool _isError = false;

  void _say(String message, {bool error = false}) => setState(() {
        _message = message;
        _isError = error;
      });

  Future<void> _write() async {
    final input = widget.input();
    if (input.name.trim().isEmpty) {
      _say('Nhập tên sản phẩm trước để viết mô tả', error: true);
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final old = widget.controller.text;
      final draft = await getIt<WriteProductDescription>()(
        name: input.name,
        categoryId: input.categoryId,
        productId: input.productId,
        price: input.price,
        notes: old,
      );
      if (!mounted) return;
      widget.controller.text = draft.description;
      _previous = old;
      _say(draft.notice ?? 'Đã viết mô tả — đọc lại và sửa trước khi lưu');
    } catch (error) {
      if (mounted) _say(AppException.from(error).message, error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _undo() {
    widget.controller.text = _previous ?? '';
    setState(() {
      _previous = null;
      _message = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final buttons = Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton.icon(
          onPressed: _loading ? null : _write,
          icon: _loading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.auto_awesome_rounded, size: 18),
          label: Text(_loading ? 'Đang viết…' : 'Viết mô tả bằng AI'),
        ),
        if (_previous != null && !_loading)
          TextButton.icon(
            onPressed: _undo,
            icon: const Icon(Icons.undo_rounded, size: 18),
            label: const Text('Hoàn tác'),
          ),
      ],
    );
    final message = _message;
    if (message == null) return buttons;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buttons,
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.sm, AppSpacing.xs),
          child: Text(
            message,
            style: AppTextStyles.caption.copyWith(color: _isError ? Theme.of(context).colorScheme.error : null),
          ),
        ),
      ],
    );
  }
}
