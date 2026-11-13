import 'package:flutter/material.dart';

import '../../../core/network/app_exception.dart';
import '../../../core/style/style.dart';
import '../domain/entities/ai.dart';

/// Nút "✨ … bằng AI" đặt dưới một ô nhập: gọi [request] (nhận chữ đang có trong ô), thay bản nháp vào ô để người dùng đọc,
/// sửa rồi mới gửi / lưu; "Hoàn tác" trả lại chữ cũ. Lời báo (bản tự động khi chưa bật AI, lỗi mạng…) hiện ngay dưới nút
/// vì các form này nằm trong bottom sheet nên SnackBar sẽ bị che.
class AiDraftButton extends StatefulWidget {
  const AiDraftButton({
    super.key,
    required this.controller,
    required this.request,
    this.label = 'Gợi ý bằng AI',
    this.busyLabel = 'Đang soạn…',
    this.doneMessage = 'Đã soạn bản nháp — đọc lại và sửa trước khi gửi',
    this.precheck,
  });

  final TextEditingController controller;

  /// Gọi máy chủ với chữ đang có trong ô.
  final Future<AiDraft> Function(String current) request;
  final String label;
  final String busyLabel;
  final String doneMessage;

  /// Trả câu báo lỗi khi chưa đủ thông tin để soạn (không gọi máy chủ), null khi được.
  final String? Function()? precheck;

  @override
  State<AiDraftButton> createState() => _AiDraftButtonState();
}

class _AiDraftButtonState extends State<AiDraftButton> {
  bool _loading = false;
  String? _previous;
  String? _message;
  bool _isError = false;

  void _say(String message, {bool error = false}) => setState(() {
        _message = message;
        _isError = error;
      });

  Future<void> _run() async {
    final problem = widget.precheck?.call();
    if (problem != null) {
      _say(problem, error: true);
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      final old = widget.controller.text;
      final draft = await widget.request(old);
      if (!mounted) return;
      widget.controller.text = draft.text;
      _previous = old;
      _say(draft.notice ?? widget.doneMessage);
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
          onPressed: _loading ? null : _run,
          icon: _loading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.auto_awesome_rounded, size: 18),
          label: Text(_loading ? widget.busyLabel : widget.label),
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
