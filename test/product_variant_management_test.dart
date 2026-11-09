import 'package:flutter/material.dart';
import 'package:flutter_skeleton/core/di/injector.dart';
import 'package:flutter_skeleton/core/enums/app_enums.dart';
import 'package:flutter_skeleton/features/admin/domain/repositories/product_variant_repository.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/create_product_variant_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_product_variant_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/get_admin_product_variants_use_case.dart';
import 'package:flutter_skeleton/features/admin/domain/usecases/update_product_variant_use_case.dart';
import 'package:flutter_skeleton/features/admin/presentation/cubit/admin_product_variant_cubit.dart';
import 'package:flutter_skeleton/features/admin/presentation/screens/product_variant_management_screen.dart';
import 'package:flutter_skeleton/features/auth/domain/entities/session.dart';
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart';
import 'package:flutter_skeleton/features/product/data/models/product_variant_response.dart';
import 'package:flutter_test/flutter_test.dart';

class _Owner implements SessionCubit {
  @override
  Session? get session => const Session(userId: 1, role: Role.storeOwner, username: 'chu');

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

class _Variants implements ProductVariantRepository {
  _Variants(this.list);

  final List<ProductVariantResponse> list;

  @override
  Future<List<ProductVariantResponse>> getProductVariants(int productId) async => list;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  tearDown(getIt.reset);

  testWidgets('thẻ phân loại trên máy hẹp: màu tên dài + "Không hoạt động" xuống dòng, không tràn', (tester) async {
    final repo = _Variants([
      ProductVariantResponse(
        id: 1,
        sku: 'NIKE-AJ1-LOW-SHATTERED-BACKBOARD-42',
        color: 'Đen trắng cam (Shattered Backboard)',
        size: '42',
        price: 3900000,
        status: 0,
      ),
      ProductVariantResponse(id: 2, sku: 'A-1', color: 'Đỏ', size: '40', price: 120000, status: 1),
    ]);
    getIt
      ..registerFactory(() => AdminProductVariantCubit(
            GetAdminProductVariantsUseCase(repo),
            CreateProductVariantUseCase(repo),
            UpdateProductVariantUseCase(repo),
            DeleteProductVariantUseCase(repo),
          ))
      ..registerSingleton<SessionCubit>(_Owner());
    // Khổ điện thoại nhỏ (giống máy báo lỗi: phần chữ chỉ còn ~180px).
    await tester.binding.setSurfaceSize(const Size(360, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: ProductVariantManagementScreen(productId: 5, productName: 'Giày')));
    await tester.pumpAndSettle();

    expect(find.text('Không hoạt động'), findsOneWidget);
    expect(find.text('Đen trắng cam (Shattered Backboard)'), findsOneWidget);
    expect(find.text('Hoạt Động'), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'không còn RenderFlex overflow');
  });
}
