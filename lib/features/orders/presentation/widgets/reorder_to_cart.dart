import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/network/app_exception.dart';
import '../../../../core/network/json_reader.dart';
import '../../../../core/navigation/app_router.dart';
import '../../data/datasources/order_api.dart';

/// Kết quả "Thêm lại vào giỏ" (BE `ReorderResponse`): số món đã thêm và các món bỏ qua / thêm thiếu kèm lý do.
class ReorderResult {
  const ReorderResult({required this.added, this.skipped = const []});

  factory ReorderResult.fromJson(Json json) => ReorderResult(
        added: json.integer('added'),
        skipped: [for (final v in (json['skipped'] as List? ?? const [])) '$v'],
      );

  final int added;
  final List<String> skipped;
}

/// Gọi `POST /orders/{id}/reorder`. Giỏ đang có hàng cửa hàng khác thì BE trả mã [otherStoreCode].
@injectable
class ReorderToCart {
  const ReorderToCart(this._api);

  final OrderApi _api;

  static const otherStoreCode = 1033;

  Future<ReorderResult> call(int orderId, {bool replace = false}) async =>
      (await _api.reorder(orderId, replace)).parse(ReorderResult.fromJson);
}

/// Kết quả một lần gọi: thành công, giỏ khác cửa hàng, hoặc lỗi khác (câu báo tiếng Việt).
typedef _Outcome = ({ReorderResult? result, bool otherStore, String? error});

/// Luồng trên màn chi tiết đơn: thêm lại vào giỏ, hỏi xoá giỏ cũ nếu khác cửa hàng, báo món bỏ qua rồi mở giỏ hàng.
Future<void> addOrderToCart(BuildContext context, int orderId) async {
  final reorder = getIt<ReorderToCart>();

  Future<_Outcome?> attempt({bool replace = false}) async {
    final run = await AppAction.run<_Outcome>(context, () async {
      try {
        return ActionResult.success((result: await reorder(orderId, replace: replace), otherStore: false, error: null));
      } catch (error) {
        final e = AppException.from(error);
        return ActionResult.success(
            (result: null, otherStore: e.code == ReorderToCart.otherStoreCode, error: e.message));
      }
    });
    return run.value;
  }

  var outcome = await attempt();
  if (outcome == null || !context.mounted) return;
  if (outcome.otherStore) {
    final ok = await AppDialogs.confirm(
      context,
      title: 'Giỏ đang có hàng cửa hàng khác',
      message: 'Mỗi đơn chỉ gồm hàng của một cửa hàng. Xoá giỏ hiện tại để thêm lại các món của đơn này?',
      confirmLabel: 'Xoá giỏ và thêm',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    outcome = await attempt(replace: true);
    if (outcome == null || !context.mounted) return;
  }
  final result = outcome.result;
  if (result == null) {
    AppToast.error(context, outcome.error ?? 'Không thêm được vào giỏ hàng');
    return;
  }
  if (result.added == 0) {
    AppToast.error(context, 'Không thêm được món nào: ${result.skipped.join('; ')}');
    return;
  }
  if (result.skipped.isNotEmpty) {
    final open = await AppDialogs.confirm(
      context,
      title: 'Đã thêm ${result.added} món vào giỏ',
      message: 'Một số món chưa thêm đủ:\n${result.skipped.map((s) => '• $s').join('\n')}',
      confirmLabel: 'Xem giỏ hàng',
      cancelLabel: 'Để sau',
    );
    if (!open) return;
  } else {
    AppToast.success(context, 'Đã thêm ${result.added} món vào giỏ hàng');
  }
  if (context.mounted) await context.router.push(const CartPageRoute());
}
