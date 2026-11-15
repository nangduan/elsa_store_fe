import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../core/color/app_colors.dart';
import '../../core/component/component.dart';
import '../../core/config/app_config.dart';
import '../../core/di/injector.dart';
import '../../core/navigation/app_router.dart';
import '../../core/network/app_exception.dart';
import '../../core/style/style.dart';
import '../../core/utils/formatters.dart';
import '../home/data/models/product_response.dart';
import '../product/data/models/product_detail_response.dart';
import '../product/domain/repositories/product_repository.dart';
import '../review/domain/review.dart';

/// Danh sách sản phẩm khách đang chọn để so sánh (tối đa [max], giữ trong phiên chạy app).
@lazySingleton
class CompareList {
  static const max = 3;

  final items = ValueNotifier<List<ProductResponse>>(const []);

  bool contains(int? id) => id != null && items.value.any((p) => p.id == id);

  /// Thêm / bỏ [product]; trả false khi đã đủ [max] sản phẩm (không thêm).
  bool toggle(ProductResponse product) {
    if (product.id == null) return false;
    if (contains(product.id)) {
      items.value = [for (final p in items.value) if (p.id != product.id) p];
      return true;
    }
    if (items.value.length >= max) return false;
    items.value = [...items.value, product];
    return true;
  }

  void remove(int id) => items.value = [for (final p in items.value) if (p.id != id) p];
}

/// Nút "So sánh" trên trang sản phẩm: thêm / bỏ khỏi danh sách; có từ 2 sản phẩm thì hiện số và mở màn so sánh.
class CompareButton extends StatelessWidget {
  const CompareButton({super.key, required this.product});

  final ProductResponse product;

  @override
  Widget build(BuildContext context) {
    final list = getIt<CompareList>();
    return ValueListenableBuilder<List<ProductResponse>>(
      valueListenable: list.items,
      builder: (context, items, _) {
        final added = list.contains(product.id);
        return IconButton(
          tooltip: added ? 'Bỏ khỏi so sánh' : 'Thêm vào so sánh',
          icon: Badge(
            isLabelVisible: items.isNotEmpty,
            label: Text('${items.length}'),
            child: Icon(added ? Icons.compare_arrows_rounded : Icons.compare_outlined,
                color: added ? AppColors.primary : null),
          ),
          onPressed: () async {
            final ok = list.toggle(product);
            if (!ok) {
              AppToast.error(context, 'Chỉ so sánh tối đa ${CompareList.max} sản phẩm — bỏ bớt một sản phẩm trước.');
              return;
            }
            final now = list.items.value;
            if (!list.contains(product.id)) {
              AppToast.info(context, 'Đã bỏ khỏi so sánh');
            } else if (now.length >= 2) {
              await context.router.push(const CompareRoute());
            } else {
              AppToast.info(context, 'Đã thêm vào so sánh — chọn thêm một sản phẩm nữa để so');
            }
          },
        );
      },
    );
  }
}

/// Một cột so sánh: chi tiết sản phẩm + tổng quan đánh giá.
class CompareEntry {
  const CompareEntry({required this.product, this.detail, this.rating, this.error});

  final ProductResponse product;
  final ProductDetailResponse? detail;
  final ReviewSummary? rating;
  final String? error;

  String get name => detail?.name ?? product.name ?? 'Sản phẩm';

  /// "450.000 ₫" hoặc "400.000 ₫ – 520.000 ₫" theo giá bán hiện tại của các phân loại.
  String get priceText {
    final prices = [
      for (final v in detail?.productVariants ?? const [])
        if ((v.salePrice ?? v.price) != null) (v.salePrice ?? v.price)!,
    ];
    if (prices.isEmpty) {
      final base = detail?.salePrice ?? detail?.basePrice ?? product.basePrice;
      return base == null ? '—' : Fmt.money(base);
    }
    prices.sort();
    return prices.first == prices.last ? Fmt.money(prices.first) : '${Fmt.money(prices.first)} – ${Fmt.money(prices.last)}';
  }

  String get colors => _distinct((v) => v.color);
  String get sizes => _distinct((v) => v.size);

  String _distinct(String? Function(dynamic v) pick) {
    final out = <String>{};
    for (final v in detail?.productVariants ?? const []) {
      final value = pick(v)?.trim();
      if (value != null && value.isNotEmpty) out.add(value);
    }
    return out.isEmpty ? '—' : out.join(', ');
  }

  String get stockText => detail?.inStock == false ? 'Hết hàng' : 'Còn hàng';

  String get ratingText =>
      rating == null || rating!.count == 0 ? 'Chưa có' : '${rating!.average?.toStringAsFixed(1).replaceAll('.', ',')}★ (${rating!.count})';
}

@RoutePage()
class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key});

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final _list = getIt<CompareList>();
  final Map<int, CompareEntry> _entries = {};

  @override
  void initState() {
    super.initState();
    _list.items.addListener(_sync);
    _sync();
  }

  @override
  void dispose() {
    _list.items.removeListener(_sync);
    super.dispose();
  }

  void _sync() {
    for (final p in _list.items.value) {
      if (!_entries.containsKey(p.id)) _load(p);
    }
    setState(() => _entries.removeWhere((id, _) => !_list.contains(id)));
  }

  Future<void> _load(ProductResponse p) async {
    _entries[p.id!] = CompareEntry(product: p);
    try {
      final results = await Future.wait([
        getIt<ProductRepository>().getProductDetail(p.id!),
        getIt<ReviewRepository>().summary(p.id!).then<ReviewSummary?>((v) => v, onError: (_) => null),
      ]);
      if (!mounted || !_list.contains(p.id)) return;
      setState(() => _entries[p.id!] =
          CompareEntry(product: p, detail: results[0] as ProductDetailResponse?, rating: results[1] as ReviewSummary?));
    } catch (error) {
      if (mounted) setState(() => _entries[p.id!] = CompareEntry(product: p, error: AppException.from(error).message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _list.items.value;
    return AppPage(
      title: 'So sánh sản phẩm',
      body: items.length < 2
          ? ListView(
              children: [
                const Gap(AppSpacing.xxl),
                AppEmptyView(
                  title: 'Chọn thêm sản phẩm để so sánh',
                  message: 'Bấm biểu tượng so sánh ở trang sản phẩm (tối đa ${CompareList.max} sản phẩm).',
                  showButton: false,
                ),
              ],
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                const labelWidth = 76.0;
                final column = ((constraints.maxWidth - 32 - labelWidth) / items.length).clamp(110.0, 220.0);
                final entries = [for (final p in items) _entries[p.id] ?? CompareEntry(product: p)];
                Widget row(String label, String Function(CompareEntry e) value, {bool strong = false}) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: labelWidth, child: Text(label, style: AppTextStyles.caption)),
                          for (final e in entries)
                            SizedBox(
                              width: column,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(
                                  e.detail == null && e.error == null ? '…' : value(e),
                                  style: strong ? AppTextStyles.bodyStrong : AppTextStyles.bodySmall,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                return SingleChildScrollView(
                  padding: AppSpacing.page,
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(width: labelWidth),
                            for (final e in entries)
                              SizedBox(
                                width: column,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: _Header(entry: e, onRemove: () => _list.remove(e.product.id!)),
                                ),
                              ),
                          ],
                        ),
                        const Divider(),
                        row('Giá', (e) => e.priceText, strong: true),
                        const Divider(height: 1),
                        row('Đánh giá', (e) => e.ratingText),
                        const Divider(height: 1),
                        row('Đã bán', (e) => Fmt.number(e.detail?.soldCount ?? 0)),
                        const Divider(height: 1),
                        row('Cửa hàng', (e) => e.detail?.storeName ?? '—'),
                        const Divider(height: 1),
                        row('Danh mục', (e) => e.detail?.categoryName ?? '—'),
                        const Divider(height: 1),
                        row('Màu', (e) => e.colors),
                        const Divider(height: 1),
                        row('Cỡ', (e) => e.sizes),
                        const Divider(height: 1),
                        row('Tình trạng', (e) => e.error ?? e.stockText),
                        const Divider(height: 1),
                        row('Phí giao', (e) => e.detail?.shippingFee == null
                            ? '—'
                            : e.detail!.shippingFee == 0
                                ? 'Miễn phí'
                                : Fmt.money(e.detail!.shippingFee)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.entry, required this.onRemove});

  final CompareEntry entry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final image = AppConfig.resolveImageUrl(entry.detail?.imageUrl ?? entry.product.imageUrl);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: image == null
                    ? Container(color: AppColors.surfaceSunk, child: const Icon(Icons.image_outlined))
                    : Image.network(image, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(color: AppColors.surfaceSunk)),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: 'Bỏ khỏi so sánh',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: onRemove,
              ),
            ),
          ],
        ),
        const Gap(AppSpacing.xs),
        InkWell(
          onTap: () => context.router.push(ProductDetailFullRoute(product: entry.product)),
          child: Text(entry.name, style: AppTextStyles.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
