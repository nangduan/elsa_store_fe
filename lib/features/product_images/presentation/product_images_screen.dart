import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/di/injector.dart';
import '../../../core/style/style.dart';
import '../data/image_file_picker.dart';
import '../domain/product_image.dart';
import 'product_images_cubit.dart';

/// Bộ ảnh của sản phẩm (chủ, quản lý, nhân viên): thêm ảnh, chọn ảnh đại diện, gỡ ảnh.
@RoutePage()
class ProductImagesScreen extends StatelessWidget {
  const ProductImagesScreen({super.key, required this.productId, this.productName});

  final int productId;
  final String? productName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductImagesCubit>().init(productId)..load(),
      child: _ImagesView(productName: productName),
    );
  }
}

class _ImagesView extends StatelessWidget {
  const _ImagesView({this.productName});

  final String? productName;

  /// Chọn ảnh, bỏ ảnh quá 5MB và phần vượt quá 10 ảnh (báo cho người dùng), rồi tải lên.
  Future<void> _add(BuildContext context, int current) async {
    final picked = await getIt<ImageFilePicker>().pick();
    if (picked.isEmpty || !context.mounted) return;
    final skipped = <String>[];
    var files = picked.where((file) => file.bytes.length <= maxImageBytes).toList();
    final tooBig = picked.length - files.length;
    if (tooBig > 0) skipped.add('$tooBig ảnh lớn hơn 5MB');
    final room = maxProductImages - current;
    if (files.length > room) {
      skipped.add('${files.length - room} ảnh vượt quá $maxProductImages ảnh');
      files = files.take(room).toList();
    }
    if (files.isEmpty) {
      AppToast.error(context, 'Không tải ảnh nào: ${skipped.join(', ')}');
      return;
    }
    final result = await AppAction.run(
      context,
      () => context.read<ProductImagesCubit>().upload(files),
      successMessage: skipped.isEmpty ? 'Đã thêm ${files.length} ảnh' : null,
    );
    if (result.isSuccess && skipped.isNotEmpty && context.mounted) {
      AppToast.info(context, 'Đã thêm ${files.length} ảnh, bỏ qua ${skipped.join(', ')}');
    }
  }

  Future<void> _actions(BuildContext context, ProductImage image) async {
    final cubit = context.read<ProductImagesCubit>();
    final action = await AppDialogs.choose<String>(
      context,
      title: image.cover ? 'Ảnh đại diện' : 'Ảnh sản phẩm',
      choices: [
        if (!image.cover)
          const AppChoice(
            value: 'cover',
            label: 'Đặt làm ảnh đại diện',
            description: 'Hiện ở danh sách sản phẩm, giỏ hàng và đơn hàng',
            icon: Icons.star_outline_rounded,
          ),
        const AppChoice(value: 'delete', label: 'Gỡ ảnh', icon: Icons.delete_outline_rounded, destructive: true),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'cover') {
      await AppAction.run(context, () => cubit.setCover(image), successMessage: 'Đã đổi ảnh đại diện');
      return;
    }
    final ok = await AppDialogs.confirm(
      context,
      title: 'Gỡ ảnh này?',
      message: image.cover
          ? 'Đây là ảnh đại diện; ảnh còn lại đầu tiên sẽ thay vào.'
          : 'Ảnh không còn hiện trên trang sản phẩm.',
      confirmLabel: 'Gỡ ảnh',
      destructive: true,
    );
    if (ok && context.mounted) {
      await AppAction.run(context, () => cubit.delete(image), successMessage: 'Đã gỡ ảnh');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductImagesCubit, LoadState<List<ProductImage>>>(
      builder: (context, state) {
        final images = state.data;
        final full = (images?.length ?? 0) >= maxProductImages;
        return AppPage(
          title: 'Ảnh sản phẩm',
          subtitle: productName,
          bottomBar: images == null
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.lineSoft)),
                    ),
                    child: AppButton(
                      label: full ? 'Đã đủ $maxProductImages ảnh' : 'Thêm ảnh',
                      icon: Icons.add_photo_alternate_outlined,
                      expand: true,
                      onPressed: full ? null : () => _add(context, images.length),
                    ),
                  ),
                ),
          body: LoadStateView<List<ProductImage>>(
            state: state,
            onRetry: context.read<ProductImagesCubit>().load,
            builder: (context, images) => ListView(
              padding: AppSpacing.page,
              children: [
                const NoticeBanner(
                  text: 'Ảnh đại diện hiện ở danh sách sản phẩm, giỏ hàng và đơn hàng. Chạm vào ảnh để đổi ảnh đại '
                      'diện hoặc gỡ ảnh. Tối đa $maxProductImages ảnh, mỗi ảnh không quá 5MB.',
                ),
                const Gap(AppSpacing.md),
                Text('${images.length}/$maxProductImages ảnh', style: AppTextStyles.captionStrong),
                const Gap(AppSpacing.sm),
                if (images.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    child: Column(
                      children: [
                        const Icon(Icons.photo_library_outlined, size: 48, color: AppColors.inkTertiary),
                        const Gap(AppSpacing.sm),
                        Text(
                          'Chưa có ảnh. Sản phẩm có ảnh dễ bán hơn.',
                          style: AppTextStyles.body.colored(AppColors.inkSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.xs,
                    crossAxisSpacing: AppSpacing.xs,
                    children: [
                      for (final image in images) _ImageTile(image: image, onTap: () => _actions(context, image)),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({required this.image, required this.onTap});

  final ProductImage image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: image.cover ? 'Ảnh đại diện' : 'Ảnh sản phẩm',
      child: InkWell(
        key: ValueKey('product-image-${image.id}'),
        borderRadius: AppRadius.mdAll,
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              NetworkThumb(path: image.url, size: constraints.maxWidth, radius: AppRadius.mdAll),
              if (image.cover)
                Positioned(
                  left: AppSpacing.xxs,
                  bottom: AppSpacing.xxs,
                  right: AppSpacing.xxs,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppRadius.smAll),
                    child: Text(
                      'Ảnh đại diện',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.colored(AppColors.onPrimary),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
