import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/color/app_colors.dart';
import '../../core/component/component.dart';
import '../../core/di/injector.dart';
import '../auth/presentation/session/session_cubit.dart';
import '../auth/presentation/session/session_navigator.dart';
import 'wishlist.dart';

/// Nút trái tim thả / bỏ yêu thích một sản phẩm. Chưa đăng nhập thì mở đăng nhập; tài khoản cửa hàng / quản trị không có
/// danh sách yêu thích nên nút ẩn đi.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId, this.size = 22, this.filled = true});

  final int? productId;
  final double size;

  /// Nền tròn trắng — đặt chồng lên ảnh sản phẩm.
  final bool filled;

  Future<void> _toggle(BuildContext context) async {
    final id = productId;
    if (id == null) return;
    if (!await SessionNavigator.ensureSignedIn(context)) return;
    final cubit = getIt<WishlistCubit>();
    if (!cubit.enabled) return;
    final result = await cubit.toggle(id);
    if (!context.mounted) return;
    if (!result.isSuccess) {
      AppToast.error(context, result.error ?? '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = getIt<SessionCubit>().session != null;
    final cubit = getIt<WishlistCubit>();
    if (productId == null || (signedIn && !cubit.enabled)) return const SizedBox.shrink();
    return BlocBuilder<WishlistCubit, Set<int>>(
      bloc: cubit,
      buildWhen: (a, b) => a.contains(productId) != b.contains(productId),
      builder: (context, ids) {
        final liked = ids.contains(productId);
        final icon = Icon(
          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: size,
          color: liked ? AppColors.danger : (filled ? AppColors.inkSecondary : AppColors.ink),
        );
        return Semantics(
          button: true,
          label: liked ? 'Bỏ yêu thích' : 'Yêu thích',
          child: InkResponse(
            onTap: () => _toggle(context),
            radius: size,
            child: filled
                ? Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                    ),
                    child: icon,
                  )
                : Padding(padding: const EdgeInsets.all(8), child: icon),
          ),
        );
      },
    );
  }
}
