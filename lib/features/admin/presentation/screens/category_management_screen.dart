import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/color/app_colors.dart';
import '../../../../core/color/status_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/text.dart';
import '../../data/models/category_request.dart';
import '../../data/models/category_response.dart';
import '../cubit/category_cubit.dart';

/// Một danh mục tầng 1 kèm các danh mục con (tầng 2) của nó.
class CategoryGroup {
  const CategoryGroup(this.parent, this.children);

  final CategoryResponse parent;
  final List<CategoryResponse> children;

  /// Gom danh sách phẳng (BE trả cha rồi tới con) thành cây 2 tầng; con mồ côi (cha đã mất) đứng thành nhóm riêng.
  static List<CategoryGroup> build(List<CategoryResponse> all) {
    final roots = all.where((c) => c.parentId == null).toList();
    final rootIds = roots.map((r) => r.id).toSet();
    return [
      for (final r in roots) CategoryGroup(r, all.where((c) => c.parentId != null && c.parentId == r.id).toList()),
      for (final orphan in all.where((c) => c.parentId != null && !rootIds.contains(c.parentId)))
        CategoryGroup(orphan, const []),
    ];
  }

  /// Lọc theo từ khoá (không phân biệt hoa thường): giữ nhóm khi tên cha khớp (giữ mọi con) hoặc có con khớp (chỉ giữ con khớp).
  static List<CategoryGroup> filter(List<CategoryGroup> groups, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return groups;
    bool hit(CategoryResponse c) => (c.name ?? '').toLowerCase().contains(q);
    return [
      for (final g in groups)
        if (hit(g.parent))
          g
        else if (g.children.any(hit))
          CategoryGroup(g.parent, g.children.where(hit).toList()),
    ];
  }
}

/// Danh mục riêng của cửa hàng (chủ / quản lý), 2 tầng: danh mục cha (tầng 1, `parent_id` trống) và danh mục con (tầng 2,
/// `parent_id` = id danh mục cha). Mỗi danh mục cha mở ra thấy các danh mục con, có nút thêm con ngay trong nhóm; sửa được tên
/// và chuyển danh mục con sang cha khác. BE chặn tầng 3, tên trùng cùng cấp trong cửa hàng, danh mục của cửa hàng khác, xoá
/// danh mục còn con / còn sản phẩm. Khách duyệt sản phẩm thì danh mục cùng tên của các cửa hàng được gộp làm một.
@RoutePage()
class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoryCubit(getIt(), getIt(), getIt(), getIt())..load(),
      child: const _CategoryView(),
    );
  }
}

class _CategoryView extends StatefulWidget {
  const _CategoryView();

  @override
  State<_CategoryView> createState() => _CategoryViewState();
}

class _CategoryViewState extends State<_CategoryView> {
  String _query = '';

  Future<void> _edit({CategoryResponse? item, int? parentId}) async {
    final cubit = context.read<CategoryCubit>();
    final roots = cubit.state.categories.where((c) => c.parentId == null && c.id != item?.id).toList();
    final request = await AppDialogs.sheet<CategoryRequest>(
      context,
      title: item == null
          ? (parentId == null ? 'Thêm danh mục cha' : 'Thêm danh mục con')
          : 'Sửa danh mục',
      builder: (_) => CategoryForm(item: item, parentId: parentId ?? item?.parentId, roots: roots),
    );
    if (request == null || !mounted) return;
    await AppAction.run(
      context,
      () => item?.id == null ? cubit.create(request) : cubit.update(item!.id!, request),
      successMessage: item == null ? 'Đã thêm danh mục' : 'Đã lưu danh mục',
    );
  }

  Future<void> _delete(CategoryResponse item) async {
    if ((item.childCount ?? 0) > 0) {
      AppToast.error(context, 'Hãy xoá hoặc chuyển ${item.childCount} danh mục con trước khi xoá "${item.name}".');
      return;
    }
    if ((item.productCount ?? 0) > 0) {
      AppToast.error(context, '"${item.name}" đang có ${item.productCount} sản phẩm — chuyển sản phẩm sang danh mục khác trước.');
      return;
    }
    final cubit = context.read<CategoryCubit>();
    final ok = await AppDialogs.confirm(
      context,
      title: 'Xoá danh mục?',
      message: 'Danh mục "${item.name}" sẽ bị xoá.',
      confirmLabel: AppStrings.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await AppAction.run(context, () => cubit.remove(item.id!), successMessage: 'Đã xoá danh mục');
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CategoryCubit>();
    return AppPage(
      title: 'Danh mục của cửa hàng',
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Danh mục cha'),
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          final groups = CategoryGroup.filter(CategoryGroup.build(state.categories), _query);
          final roots = state.categories.where((c) => c.parentId == null).length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Tìm danh mục',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: AppColors.surfaceSunk,
                    border: OutlineInputBorder(borderRadius: AppRadius.smAll, borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (state.categories.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: Text(
                    '$roots danh mục cha · ${state.categories.length - roots} danh mục con',
                    style: AppTextStyles.caption,
                  ),
                ),
              Expanded(
                child: state.status.isLoading && state.categories.isEmpty
                    ? const AppLoadingView()
                    : state.categories.isEmpty && state.loadError != null
                        ? AppFailureView.fromError(state.loadError!, onRetry: cubit.load)
                        : RefreshIndicator(
                            onRefresh: cubit.load,
                            child: groups.isEmpty
                                ? ListView(
                                    children: [
                                      const Gap(AppSpacing.xxl),
                                      AppEmptyView(
                                        title: state.categories.isEmpty ? 'Chưa có danh mục nào' : 'Không tìm thấy danh mục',
                                        message: state.categories.isEmpty
                                            ? 'Tạo danh mục cha (vd. Áo sơ mi) rồi thêm danh mục con (vd. Sơ mi ngắn tay) — '
                                                'danh mục chỉ dùng cho sản phẩm của cửa hàng mình.'
                                            : null,
                                        showButton: false,
                                      ),
                                    ],
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.bottomBarClearance),
                                    itemCount: groups.length,
                                    separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
                                    itemBuilder: (context, i) => CategoryGroupCard(
                                      group: groups[i],
                                      expanded: _query.trim().isNotEmpty,
                                      onAddChild: (p) => _edit(parentId: p.id),
                                      onEdit: (c) => _edit(item: c),
                                      onDelete: _delete,
                                    ),
                                  ),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Thẻ một danh mục cha: tên, số danh mục con / sản phẩm, nút sửa / xoá; mở ra thấy danh mục con và nút thêm con.
class CategoryGroupCard extends StatelessWidget {
  const CategoryGroupCard({
    super.key,
    required this.group,
    required this.onAddChild,
    required this.onEdit,
    required this.onDelete,
    this.expanded = false,
  });

  final CategoryGroup group;
  final bool expanded;
  final ValueChanged<CategoryResponse> onAddChild;
  final ValueChanged<CategoryResponse> onEdit;
  final ValueChanged<CategoryResponse> onDelete;

  @override
  Widget build(BuildContext context) {
    final parent = group.parent;
    final isOrphan = parent.parentId != null;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: PageStorageKey('category-${parent.id}-$expanded'),
          initiallyExpanded: expanded,
          tilePadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
          leading: const Icon(Icons.layers_rounded, color: AppColors.primary),
          title: Text(parent.name ?? '—', style: AppTextStyles.bodyStrong),
          subtitle: Text(
            isOrphan
                ? 'Danh mục con mất danh mục cha'
                : '${group.children.length} danh mục con · ${parent.productCount ?? 0} sản phẩm',
            style: AppTextStyles.caption,
          ),
          trailing: _Actions(item: parent, onEdit: onEdit, onDelete: onDelete),
          children: [
            for (final child in group.children)
              ListTile(
                dense: true,
                contentPadding: const EdgeInsets.only(left: 8),
                leading: const Icon(Icons.subdirectory_arrow_right_rounded, color: AppColors.inkTertiary),
                title: Text(child.name ?? '—', style: AppTextStyles.bodyMedium),
                subtitle: Text('${child.productCount ?? 0} sản phẩm', style: AppTextStyles.caption),
                trailing: _Actions(item: child, onEdit: onEdit, onDelete: onDelete),
              ),
            if (!isOrphan)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => onAddChild(parent),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text('Thêm danh mục con vào "${parent.name}"', overflow: TextOverflow.ellipsis),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.item, required this.onEdit, required this.onDelete});

  final CategoryResponse item;
  final ValueChanged<CategoryResponse> onEdit;
  final ValueChanged<CategoryResponse> onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Sửa ${item.name}',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.edit_outlined, size: 20),
          onPressed: () => onEdit(item),
        ),
        IconButton(
          tooltip: 'Xoá ${item.name}',
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.delete_outline_rounded, size: 20, color: StatusTone.danger.colors.foreground),
          onPressed: () => onDelete(item),
        ),
      ],
    );
  }
}

/// Form tên + danh mục cha (chỉ chọn trong các danh mục tầng 1; danh mục cha đang có con thì không đổi được tầng).
class CategoryForm extends StatefulWidget {
  const CategoryForm({super.key, this.item, this.parentId, required this.roots});

  final CategoryResponse? item;
  final int? parentId;

  /// Danh mục tầng 1 có thể làm cha (đã bỏ chính danh mục đang sửa).
  final List<CategoryResponse> roots;

  @override
  State<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> {
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late int? _parentId = widget.parentId;

  bool get _hasChildren => (widget.item?.childCount ?? 0) > 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(label: 'Tên danh mục', controller: _name, maxLength: 100, autofocus: widget.item == null),
        const Gap(AppSpacing.sm),
        DropdownButtonFormField<int?>(
          initialValue: _parentId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Thuộc danh mục cha'),
          items: [
            const DropdownMenuItem<int?>(value: null, child: Text('Không — đây là danh mục cha (tầng 1)')),
            for (final r in widget.roots) DropdownMenuItem<int?>(value: r.id, child: Text(r.name ?? '—')),
          ],
          onChanged: _hasChildren ? null : (v) => setState(() => _parentId = v),
        ),
        if (_hasChildren)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Text('Danh mục này đang có ${widget.item!.childCount} danh mục con nên phải là danh mục cha.',
                style: AppTextStyles.caption),
          ),
        const Gap(AppSpacing.md),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _name,
          builder: (context, value, _) => AppButton(
            label: 'Lưu',
            icon: Icons.check_rounded,
            expand: true,
            onPressed: value.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop(CategoryRequest(name: value.text.trim(), parentId: _parentId)),
          ),
        ),
      ],
    );
  }
}
