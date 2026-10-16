import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/bloc/load_state.dart';
import '../../../../core/bloc/paged_cubit.dart';
import '../../../../core/color/app_colors.dart';
import '../../../../core/component/component.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/navigation/app_router.dart';
import '../../../../core/style/style.dart';
import '../../../../core/text/error_strings.dart';
import '../../../../core/utils/formatters.dart';
import '../../../ai/presentation/ai_widgets.dart';
import '../../../home/data/models/category_response.dart';
import '../../../home/data/models/product_response.dart';
import '../../../home/domain/usecases/get_categories_use_case.dart';
import '../../domain/search.dart';
import '../search_cubits.dart';
import '../widgets/product_grid_card.dart';
import '../widgets/search_filter_sheet.dart';

/// Danh mục để gợi ý / lọc: danh mục con nếu có (cụ thể hơn), không thì danh mục gốc — giống trang chủ.
@injectable
class SearchCategoriesCubit extends LoadCubit<List<CategoryResponse>> {
  SearchCategoriesCubit(this._categories);

  final GetCategoriesUseCase _categories;

  @override
  Future<void> load() => guard(() async {
        final all = await _categories();
        final children = all.where((c) => c.parentId != null).toList();
        return children.isEmpty ? all : children;
      });
}

/// Tìm sản phẩm trên mọi cửa hàng: từ khoá (tên, mô tả, danh mục — không phân biệt dấu nhờ collation của MySQL), lọc
/// danh mục / khoảng giá, sắp xếp. Chưa tìm gì thì hiện lịch sử tìm và danh mục gợi ý.
@RoutePage()
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.initialKeyword = '', this.showAll = false, this.initialCategoryId});

  final String initialKeyword;

  /// Mở sẵn lọc một danh mục (banner trang chủ trỏ tới danh mục).
  final int? initialCategoryId;

  /// Mở sẵn toàn bộ sản phẩm, mới nhất trước ("Xem tất cả" ở trang chủ).
  final bool showAll;

  @override
  Widget build(BuildContext context) {
    final initial = SearchQuery(keyword: initialKeyword, showAll: showAll, categoryId: initialCategoryId);
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SearchResultsCubit>()..apply(initial)),
        BlocProvider(create: (_) => getIt<SearchHistoryCubit>()),
        BlocProvider(create: (_) => getIt<SearchSuggestionsCubit>()),
        BlocProvider(create: (_) => getIt<SearchCategoriesCubit>()..load()),
      ],
      child: _SearchView(initialKeyword: initialKeyword),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView({required this.initialKeyword});

  final String initialKeyword;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  late final _input = TextEditingController(text: widget.initialKeyword);
  final _focus = FocusNode();

  SearchResultsCubit get _results => context.read<SearchResultsCubit>();

  /// Đang gõ một từ khoá khác với từ khoá đã tìm: hiện gợi ý thay cho kết quả.
  bool _suggesting = false;
  String _lastText = '';

  @override
  void initState() {
    super.initState();
    _lastText = _input.text;
    _input.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _input.removeListener(_onTextChanged);
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _input.text;
    // Listener còn chạy khi chỉ đổi vị trí con trỏ: bỏ qua nếu chữ không đổi.
    if (text == _lastText) return;
    _lastText = text;
    final suggesting = _focus.hasFocus && text.trim() != _results.query.keyword.trim();
    context.read<SearchSuggestionsCubit>().typing(suggesting ? text : '');
    if (suggesting != _suggesting) setState(() => _suggesting = suggesting);
  }

  void _stopSuggesting() {
    context.read<SearchSuggestionsCubit>().clear();
    if (_suggesting) setState(() => _suggesting = false);
  }

  Future<void> _search(String keyword) async {
    final term = keyword.trim();
    _stopSuggesting();
    _input.text = term;
    _lastText = term;
    _focus.unfocus();
    if (term.isNotEmpty) await context.read<SearchHistoryCubit>().add(term);
    await _results.apply(_results.query.copyWith(keyword: term));
  }

  Future<void> _byCategory(CategoryResponse category) async {
    _focus.unfocus();
    await _results.apply(_results.query.copyWith(categoryId: () => category.id, categoryName: () => category.name));
  }

  Future<void> _clear() async {
    _stopSuggesting();
    _input.clear();
    await _results.apply(const SearchQuery());
  }

  Future<void> _openFilters() async {
    final categories = context.read<SearchCategoriesCubit>().state.data ?? const <CategoryResponse>[];
    final next = await SearchFilterSheet.show(context, query: _results.query, categories: categories);
    if (next != null && mounted) await _results.apply(next.copyWith(showAll: true));
  }

  @override
  Widget build(BuildContext context) {
    // Nhúng làm tab (hoặc chạy trong test không có router) thì không có màn trước để quay lại.
    final canPop = StackRouterScope.of(context)?.controller.canPop() ?? false;
    return AppPage(
      title: 'Tìm kiếm',
      automaticallyImplyLeading: canPop,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: _input,
              builder: (context, value, _) => TextField(
                controller: _input,
                focusNode: _focus,
                textInputAction: TextInputAction.search,
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: 'Tìm giày, áo, túi, cửa hàng…',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(tooltip: 'Xoá', icon: const Icon(Icons.close_rounded), onPressed: _clear),
                  filled: true,
                  fillColor: AppColors.surfaceSunk,
                  border: const OutlineInputBorder(borderRadius: AppRadius.mdAll, borderSide: BorderSide.none),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchSuggestionsCubit, SearchSuggestions>(
              builder: (context, suggestions) => _suggesting && !suggestions.isEmpty
                  ? _TypingSuggestions(
                      text: _input.text.trim(),
                      suggestions: suggestions,
                      onSearch: _search,
                      onStore: (store) {
                        _stopSuggesting();
                        _focus.unfocus();
                        context.router.push(StorePageRoute(storeId: store.id));
                      },
                    )
                  : BlocBuilder<SearchResultsCubit, PagedState<ProductResponse>>(
                      builder: (context, state) => _results.query.isEmpty
                          ? _Suggestions(onSearch: _search, onCategory: _byCategory)
                          : _Results(state: state, onFilter: _openFilters),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Đang gõ: tìm đúng chữ đang gõ, tên sản phẩm gợi ý, cửa hàng khớp tên.
class _TypingSuggestions extends StatelessWidget {
  const _TypingSuggestions({
    required this.text,
    required this.suggestions,
    required this.onSearch,
    required this.onStore,
  });

  final String text;
  final SearchSuggestions suggestions;
  final ValueChanged<String> onSearch;
  final ValueChanged<StoreSuggestion> onStore;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      children: [
        ListTile(
          leading: const Icon(Icons.search_rounded),
          title: Text('Tìm "$text"', maxLines: 1, overflow: TextOverflow.ellipsis),
          onTap: () => onSearch(text),
        ),
        for (final keyword in suggestions.keywords)
          ListTile(
            leading: const Icon(Icons.north_west_rounded, color: AppColors.inkTertiary),
            title: Text(keyword, maxLines: 1, overflow: TextOverflow.ellipsis),
            onTap: () => onSearch(keyword),
          ),
        if (suggestions.stores.isNotEmpty) ...[
          const Divider(),
          for (final store in suggestions.stores)
            ListTile(
              leading: NetworkThumb(
                path: store.imageUrl,
                size: 36,
                radius: BorderRadius.circular(18),
                icon: Icons.storefront_outlined,
              ),
              title: Text(store.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: const Text('Cửa hàng'),
              onTap: () => onStore(store),
            ),
        ],
      ],
    );
  }
}

/// Chưa tìm gì: trợ lý AI, lịch sử tìm, danh mục gợi ý.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onSearch, required this.onCategory});

  final ValueChanged<String> onSearch;
  final ValueChanged<CategoryResponse> onCategory;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppSpacing.page,
      children: [
        const AiAssistantEntry(margin: EdgeInsets.only(bottom: AppSpacing.md)),
        BlocBuilder<SearchHistoryCubit, List<String>>(
          builder: (context, history) {
            if (history.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Tìm gần đây', style: AppTextStyles.subtitle)),
                    AppButton.text(label: 'Xoá hết', onPressed: context.read<SearchHistoryCubit>().clear),
                  ],
                ),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    for (final term in history)
                      InputChip(
                        avatar: const Icon(Icons.history_rounded, size: 18),
                        label: Text(term),
                        onPressed: () => onSearch(term),
                        onDeleted: () => context.read<SearchHistoryCubit>().remove(term),
                      ),
                  ],
                ),
                const Gap(AppSpacing.md),
              ],
            );
          },
        ),
        Text('Danh mục', style: AppTextStyles.subtitle),
        const Gap(AppSpacing.xs),
        BlocBuilder<SearchCategoriesCubit, LoadState<List<CategoryResponse>>>(
          builder: (context, state) {
            final categories = state.data;
            if (categories == null) {
              return state.isFailure
                  ? Text(state.error ?? ErrorStrings.unknown, style: AppTextStyles.bodySmall)
                  : const Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    );
            }
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                for (final c in categories) ActionChip(label: Text(c.name ?? '-'), onPressed: () => onCategory(c)),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Đã tìm: số kết quả, sắp xếp, bộ lọc, lưới sản phẩm (cuộn gần cuối tự tải thêm).
class _Results extends StatelessWidget {
  const _Results({required this.state, required this.onFilter});

  final PagedState<ProductResponse> state;
  final VoidCallback onFilter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchResultsCubit>();
    final query = cubit.query;
    final chips = <String>[
      if (query.categoryName != null) query.categoryName!,
      if (query.minPrice != null || query.maxPrice != null)
        '${query.minPrice == null ? '0' : Fmt.money(query.minPrice)} – ${query.maxPrice == null ? '∞' : Fmt.money(query.maxPrice)}',
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  state.status == ViewStatus.success ? '${Fmt.number(state.total)} sản phẩm' : 'Đang tìm…',
                  style: AppTextStyles.caption,
                ),
              ),
              PopupMenuButton<SearchSort>(
                tooltip: 'Sắp xếp',
                initialValue: query.sort,
                onSelected: (sort) => cubit.apply(query.copyWith(sort: sort)),
                itemBuilder: (_) => [
                  for (final sort in SearchSort.values) PopupMenuItem(value: sort, child: Text(sort.label)),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort_rounded, size: 18),
                      const Gap(4),
                      Text(query.sort.label, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Bộ lọc',
                onPressed: onFilter,
                icon: Badge(
                  isLabelVisible: query.filterCount > 0,
                  label: Text('${query.filterCount}'),
                  child: const Icon(Icons.tune_rounded),
                ),
              ),
            ],
          ),
        ),
        if (chips.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: AppSpacing.xs,
                children: [for (final c in chips) Chip(label: Text(c), visualDensity: VisualDensity.compact)],
              ),
            ),
          ),
        Expanded(child: _grid(context, cubit)),
      ],
    );
  }

  Widget _grid(BuildContext context, SearchResultsCubit cubit) {
    if (state.items.isEmpty) {
      if (state.status == ViewStatus.failure) {
        return AppFailureView(message: state.error ?? ErrorStrings.unknown, kind: state.errorKind, onRetry: cubit.load);
      }
      if (state.status != ViewStatus.success) return const AppLoadingView();
      return ListView(
        children: const [
          Gap(AppSpacing.xxl),
          AppEmptyView(
            title: 'Không tìm thấy sản phẩm',
            message: 'Thử từ khoá ngắn hơn, bỏ bớt bộ lọc hoặc hỏi trợ lý AI.',
            showButton: false,
          ),
        ],
      );
    }
    return RefreshIndicator(
      onRefresh: cubit.load,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) cubit.loadMore();
          return false;
        },
        child: GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, AppSpacing.bottomBarClearance),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 18,
            crossAxisSpacing: 14,
            childAspectRatio: 0.68,
          ),
          itemCount: state.items.length + (state.loadingMore ? 1 : 0),
          itemBuilder: (context, index) => index < state.items.length
              ? ProductGridCard(product: state.items[index])
              : const AppLoadingView(),
        ),
      ),
    );
  }
}
