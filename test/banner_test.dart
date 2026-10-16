import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/features/home/data/banners_data.dart';
import 'package:flutter_skeleton/features/home/presentation/banner_management_screen.dart';
import 'package:flutter_skeleton/features/home/presentation/widgets/home_banners.dart';
import 'package:flutter_test/flutter_test.dart';

class _Banners implements BannerRepository {
  final items = <HomeBanner>[
    const HomeBanner(id: 1, title: 'Sale 10.10', subtitle: 'Giảm đến 50%', linkType: BannerLinkType.search, linkValue: 'giày'),
    const HomeBanner(id: 2, title: 'Cửa hàng mới', linkType: BannerLinkType.store, linkValue: '5', active: false),
  ];
  final deleted = <int>[];

  @override
  Future<List<HomeBanner>> showing() async => items.where((b) => b.active).toList();

  @override
  Future<List<HomeBanner>> all() async => List.of(items);

  @override
  Future<HomeBanner> save(BannerDraft draft, {int? id}) => throw UnimplementedError();

  @override
  Future<void> delete(int id) async {
    deleted.add(id);
    items.removeWhere((b) => b.id == id);
  }
}

void main() {
  tearDown(getIt.reset);

  test('đọc banner và gửi liên kết đúng loại', () {
    final b = BannerRepositoryImpl.fromJson(
        {'id': 1, 'title': 'A', 'linkType': 'PRODUCT', 'linkValue': '10', 'sortOrder': 2, 'active': true});
    expect((b.linkType, b.targetId, b.sortOrder), (BannerLinkType.product, 10, 2));
    expect(BannerLinkType.parse('LẠ'), BannerLinkType.none);
    expect(const BannerDraft(title: ' X ', linkType: BannerLinkType.none, linkValue: 'bỏ').toJson()['linkValue'], isNull);
    expect(const BannerDraft(title: 'X', linkType: BannerLinkType.search, linkValue: ' giày ').toJson()['linkValue'], 'giày');
  });

  testWidgets('trang chủ: băng chuyền chỉ hiện banner đang bật; không có banner thì ẩn', (tester) async {
    final repo = _Banners();
    getIt.registerFactory<HomeBannersCubit>(() => HomeBannersCubit(repo));
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: HomeBannerCarousel())));
    await tester.pump();
    expect(find.text('Sale 10.10'), findsOneWidget);
    expect(find.text('Giảm đến 50%'), findsOneWidget);
    expect(find.text('Cửa hàng mới'), findsNothing);

    repo.items.clear();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: HomeBannerCarousel(key: ValueKey('empty')))));
    await tester.pump();
    expect(find.byType(PageView), findsNothing);
  });

  testWidgets('ADMIN: danh sách banner có trạng thái, xoá được', (tester) async {
    final repo = _Banners();
    getIt.registerFactory<BannerManagementCubit>(() => BannerManagementCubit(repo));
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: BannerManagementScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Đang hiện'), findsOneWidget);
    expect(find.text('Đang tắt'), findsOneWidget);
    await tester.tap(find.byTooltip('Xoá Cửa hàng mới'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xoá').last);
    await tester.pumpAndSettle();
    expect(repo.deleted, [2]);
    expect(find.text('Cửa hàng mới'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
