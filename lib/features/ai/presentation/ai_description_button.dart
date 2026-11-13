import 'package:flutter/material.dart';

import '../../../core/di/injector.dart';
import '../domain/entities/ai.dart';
import '../domain/usecases/ai_usecases.dart';
import 'ai_draft_button.dart';

/// Thông tin sản phẩm đang nhập trong form, đọc lúc bấm nút.
typedef ProductDescriptionInput = ({String name, int? categoryId, int? productId, double? price});

/// "Viết mô tả bằng AI" dưới ô mô tả: chữ đang có trong ô được gửi làm gợi ý, bản nháp thay vào ô để người bán đọc, sửa
/// rồi mới lưu; "Hoàn tác" trả lại chữ cũ. Máy chủ chưa bật AI thì nhận mẫu soạn sẵn từ thông tin đã nhập.
class AiDescriptionButton extends StatelessWidget {
  const AiDescriptionButton({super.key, required this.controller, required this.input});

  final TextEditingController controller;
  final ProductDescriptionInput Function() input;

  @override
  Widget build(BuildContext context) {
    return AiDraftButton(
      controller: controller,
      label: 'Viết mô tả bằng AI',
      busyLabel: 'Đang viết…',
      doneMessage: 'Đã viết mô tả — đọc lại và sửa trước khi lưu',
      precheck: () => input().name.trim().isEmpty ? 'Nhập tên sản phẩm trước để viết mô tả' : null,
      request: (current) async {
        final value = input();
        final draft = await getIt<WriteProductDescription>()(
          name: value.name,
          categoryId: value.categoryId,
          productId: value.productId,
          price: value.price,
          notes: current,
        );
        return AiDraft(text: draft.description, ai: draft.ai, notice: draft.notice);
      },
    );
  }
}
