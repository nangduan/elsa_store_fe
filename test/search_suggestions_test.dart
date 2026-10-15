import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/network/paged.dart';
import 'package:flutter_skeleton/core/storage/app_preferences.dart';
import 'package:flutter_skeleton/features/ai/domain/repositories/ai_repository.dart';
import 'package:flutter_skeleton/features/ai/domain/usecases/ai_usecases.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/home/data/models/product_response.dart';
import 'package:flutter_skeleton/features/home/domain/repositories/home_repository.dart';
import 'package:flutter_skeleton/features/home/domain/usecases/get_categories_use_case.dart';
import 'package:flutter_skeleton/features/search/data/search_data.dart';
import 'package:flutter_skeleton/features/search/domain/search.dart';
import 'package:flutter_skeleton/features/search/presentation/screens/search_screen.dart';
import 'package:flutter_skeleton/features/search/presentation/search_cubits.dart';
import 'package:flutter_skeleton/features/wishlist/wishlist.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Search implements SearchRepository {
  final keywords = <String>[];

  @override
  Future<Paged<ProductResponse>> search(SearchQuery query, {required int page, required int size}) async {
    keywords.add(query.keyword);
    return Paged(
      items: [ProductResponse(id: 1, name: 'Giày chạy bộ Nike', basePrice: 900000)],
      page: 0,
      size: size,
      totalElements: 1,
      totalPages: 1,
    );
  }
}

class _Suggest implements SearchSuggestionRepository {
  final asked = <String>[];

  @override
  Future<SearchSuggestions> suggestions(String keyword) async {
    asked.add(keyword);
    return const SearchSuggestions(
      keywords: ['Giày chạy bộ Nike', 'Giày da nam'],
      stores: [StoreSuggestion(id: 7, name: 'Giày Elsa Q1')],
    );
  }
}

class _NoCategories implements HomeRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Guest implements SessionCubit {
  @override
  Session? get session => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoWishlist implements WishlistRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _NoAi implements AiRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Future<(_Search, _Suggest)> _pump(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = AppPreferences(await SharedPreferences.getInstance());
  final search = _Search();
  final suggest = _Suggest();
  getIt
    ..registerFactory<SearchResultsCubit>(() => SearchResultsCubit(search))
    ..registerFactory<SearchHistoryCubit>(() => SearchHistoryCubit(SearchHistoryStore(prefs)))
    ..registerFactory<SearchSuggestionsCubit>(() => SearchSuggestionsCubit(suggest))
    ..registerFactory<SearchCategoriesCubit>(() => SearchCategoriesCubit(GetCategoriesUseCase(_NoCategories())))
    ..registerSingleton<AiAvailability>(AiAvailability(_NoAi()))
    ..registerSingleton<SessionCubit>(_Guest())
    ..registerSingleton<WishlistCubit>(WishlistCubit.watching(_NoWishlist(), const Stream.empty(), null));
  addTearDown(() async => getIt.reset());
  await tester.binding.setSurfaceSize(const Size(400, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const MaterialApp(home: SearchScreen()));
  await tester.pumpAndSettle();
  return (search, suggest);
}

void main() {
  testWidgets('gõ từ 2 ký tự: hiện gợi ý sau khi ngừng gõ; chạm gợi ý thì tìm luôn', (tester) async {
    final (search, suggest) = await _pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'g');
    await tester.pump(const Duration(milliseconds: 400));
    expect(suggest.asked, isEmpty, reason: '1 ký tự chưa gợi ý');

    await tester.enterText(find.byType(TextField), 'gi');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'giay');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(suggest.asked, ['giay'], reason: 'chỉ gọi BE một lần sau khi ngừng gõ');
    expect(find.text('Tìm "giay"'), findsOneWidget);
    expect(find.text('Giày da nam'), findsOneWidget);
    expect(find.text('Giày Elsa Q1'), findsOneWidget);

    await tester.tap(find.text('Giày da nam'));
    await tester.pumpAndSettle();
    expect(search.keywords.last, 'Giày da nam');
    expect(find.text('Tìm "giay"'), findsNothing, reason: 'tìm xong thì ẩn gợi ý, hiện kết quả');
    expect(find.text('Giày chạy bộ Nike'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('xoá chữ đang gõ thì ẩn gợi ý', (tester) async {
    await _pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'giay');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Tìm "giay"'), findsOneWidget);
    await tester.tap(find.byTooltip('Xoá'));
    await tester.pumpAndSettle();
    expect(find.text('Tìm "giay"'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
