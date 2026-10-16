import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/bloc/load_state.dart';
import '../../../core/color/app_colors.dart';
import '../../../core/color/status_colors.dart';
import '../../../core/component/component.dart';
import '../../../core/config/app_config.dart';
import '../../../core/di/injector.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/style/style.dart';
import '../../../core/text/text.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/image_file_picker.dart';
import '../data/banners_data.dart';

@injectable
class BannerManagementCubit extends LoadCubit<List<HomeBanner>> {
  BannerManagementCubit(this._repository);

  final BannerRepository _repository;

  @override
  Future<void> load() => guard(_repository.all);

  Future<ActionResult<HomeBanner>> save(BannerDraft draft, {int? id}) async {
    final result = await runAction(() => _repository.save(draft, id: id));
    if (result.isSuccess) await load();
    return result;
  }

  Future<ActionResult<void>> delete(HomeBanner banner) async {
    final result = await runAction(() => _repository.delete(banner.id));
    if (result.isSuccess && !isClosed) {
      emit(state.toSuccess([for (final b in state.data ?? const <HomeBanner>[]) if (b.id != banner.id) b]));
    }
    return result;
  }
}

/// ADMIN quản lý banner trang chủ: thêm, sửa, bật / tắt, xoá.
@RoutePage()
class BannerManagementScreen extends StatelessWidget {
  const BannerManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<BannerManagementCubit>()..load(), child: const _BannerListView());
  }
}

class _BannerListView extends StatelessWidget {
  const _BannerListView();

  Future<void> _edit(BuildContext context, [HomeBanner? banner]) async {
    final cubit = context.read<BannerManagementCubit>();
    final draft = await context.router.push<BannerDraft>(BannerFormRoute(banner: banner));
    if (draft == null || !context.mounted) return;
    await AppAction.run(context, () => cubit.save(draft, id: banner?.id), successMessage: 'Đã lưu banner');
  }

  Future<void> _delete(BuildContext context, HomeBanner banner) async {
    final cubit = context.read<BannerManagementCubit>();
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá banner "${banner.title}"?',
      message: 'Banner sẽ biến khỏi trang chủ.',
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (ok && context.mounted) await AppAction.run(context, () => cubit.delete(banner), successMessage: 'Đã xoá');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BannerManagementCubit>();
    return AppPage(
      title: 'Banner trang chủ',
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppButton(label: 'Thêm banner', icon: Icons.add_rounded, expand: true, onPressed: () => _edit(context)),
        ),
      ),
      body: BlocBuilder<BannerManagementCubit, LoadState<List<HomeBanner>>>(
        builder: (context, state) => LoadStateView<List<HomeBanner>>(
          state: state,
          onRetry: cubit.load,
          isEmpty: (items) => items.isEmpty,
          empty: const AppEmptyView(
            title: 'Chưa có banner',
            message: 'Thêm banner để giới thiệu khuyến mãi, sản phẩm hoặc cửa hàng nổi bật ở đầu trang chủ.',
            showButton: false,
          ),
          builder: (context, items) => ListView.separated(
            padding: AppSpacing.page,
            itemCount: items.length,
            separatorBuilder: (_, __) => const Gap(AppSpacing.xs),
            itemBuilder: (context, index) {
              final banner = items[index];
              final expired = banner.endsAt != null && banner.endsAt!.isBefore(DateTime.now());
              final (label, tone) = !banner.active
                  ? ('Đang tắt', StatusTone.neutral)
                  : expired
                      ? ('Hết hạn', StatusTone.warning)
                      : ('Đang hiện', StatusTone.success);
              return AppCard(
                onTap: () => _edit(context, banner),
                child: Row(
                  children: [
                    NetworkThumb(path: banner.imageUrl, size: 56, icon: Icons.panorama_outlined),
                    const Gap(AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(banner.title, style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(
                            [
                              banner.linkType.label + (banner.linkType.needsValue ? ': ${banner.linkValue ?? ''}' : ''),
                              if (banner.endsAt != null) 'đến ${Fmt.date(banner.endsAt)}',
                            ].join(' · '),
                            style: AppTextStyles.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Gap(2),
                          StatusBadge(label: label, tone: tone),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Xoá ${banner.title}',
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.inkTertiary),
                      onPressed: () => _delete(context, banner),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Thêm / sửa banner; lưu thì trả [BannerDraft] cho màn danh sách.
@RoutePage()
class BannerFormScreen extends StatefulWidget {
  const BannerFormScreen({super.key, this.banner});

  final HomeBanner? banner;

  @override
  State<BannerFormScreen> createState() => _BannerFormScreenState();
}

class _BannerFormScreenState extends State<BannerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.banner?.title);
  late final _subtitle = TextEditingController(text: widget.banner?.subtitle);
  late final _value = TextEditingController(text: widget.banner?.linkValue);
  late final _order = TextEditingController(text: '${widget.banner?.sortOrder ?? 0}');
  late BannerLinkType _type = widget.banner?.linkType ?? BannerLinkType.none;
  late bool _active = widget.banner?.active ?? true;
  late DateTime? _endsAt = widget.banner?.endsAt;
  PickedImage? _image;

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _value.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await getIt<ImageFilePicker>().pick(multiple: false);
    if (picked.isEmpty || !mounted) return;
    final image = picked.first;
    if (image.tooLarge) {
      AppToast.info(context, 'Ảnh quá 5MB, hãy chọn ảnh nhỏ hơn');
      return;
    }
    setState(() => _image = image);
  }

  Future<void> _pickEnd() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      initialDate: _endsAt ?? now.add(const Duration(days: 7)),
      helpText: 'Hiện đến hết ngày',
    );
    if (picked != null) setState(() => _endsAt = DateTime(picked.year, picked.month, picked.day, 23, 59));
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.router.maybePop(BannerDraft(
      title: _title.text,
      subtitle: _subtitle.text,
      linkType: _type,
      linkValue: _value.text,
      sortOrder: int.tryParse(_order.text.trim()) ?? 0,
      active: _active,
      endsAt: _endsAt,
      image: _image,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = _image?.bytes;
    final url = AppConfig.resolveImageUrl(widget.banner?.imageUrl);
    return AppPage(
      title: widget.banner == null ? 'Thêm banner' : 'Sửa banner',
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppButton(label: 'Lưu banner', expand: true, onPressed: _save),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: AppSpacing.page,
          children: [
            InkWell(
              onTap: _pickImage,
              borderRadius: AppRadius.mdAll,
              child: AspectRatio(
                aspectRatio: 2.2,
                child: ClipRRect(
                  borderRadius: AppRadius.mdAll,
                  child: bytes != null
                      ? Image.memory(bytes, fit: BoxFit.cover)
                      : url != null
                          ? Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const _ImageHint())
                          : const _ImageHint(),
                ),
              ),
            ),
            const Gap(AppSpacing.md),
            AppTextField(
              label: 'Tiêu đề',
              controller: _title,
              maxLength: 100,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Nhập tiêu đề' : null,
            ),
            const Gap(AppSpacing.sm),
            AppTextField(label: 'Dòng phụ (không bắt buộc)', controller: _subtitle, maxLength: 200),
            const Gap(AppSpacing.sm),
            DropdownButtonFormField<BannerLinkType>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Chạm vào banner thì mở'),
              items: [for (final t in BannerLinkType.values) DropdownMenuItem(value: t, child: Text(t.label))],
              onChanged: (t) => setState(() => _type = t ?? BannerLinkType.none),
            ),
            if (_type.needsValue) ...[
              const Gap(AppSpacing.sm),
              AppTextField(
                label: _type == BannerLinkType.search ? 'Từ khoá tìm kiếm' : 'Mã (id) ${_type.label.split(' ').first.toLowerCase()}',
                controller: _value,
                keyboardType: _type == BannerLinkType.search ? TextInputType.text : TextInputType.number,
                inputFormatters: _type == BannerLinkType.search ? null : [FilteringTextInputFormatter.digitsOnly],
                validator: (v) => (v ?? '').trim().isEmpty ? 'Nhập giá trị liên kết' : null,
              ),
            ],
            const Gap(AppSpacing.sm),
            AppTextField(
              label: 'Thứ tự (nhỏ hiện trước)',
              controller: _order,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              title: const Text('Đang hiện trên trang chủ'),
              onChanged: (v) => setState(() => _active = v),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(_endsAt == null ? 'Không giới hạn thời gian' : 'Hiện đến ${Fmt.date(_endsAt)}'),
              trailing: _endsAt == null
                  ? const Icon(Icons.chevron_right_rounded)
                  : IconButton(
                      tooltip: 'Bỏ hạn',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _endsAt = null),
                    ),
              onTap: _pickEnd,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageHint extends StatelessWidget {
  const _ImageHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceSunk,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.add_photo_alternate_outlined, color: AppColors.inkTertiary, size: 32),
          const Gap(4),
          Text('Chọn ảnh ngang (tỉ lệ khoảng 2:1)', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
