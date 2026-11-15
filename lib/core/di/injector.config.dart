// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:flutter_skeleton/core/di/app_module.dart' as _i441;
import 'package:flutter_skeleton/core/network/dio_client.dart' as _i128;
import 'package:flutter_skeleton/core/network/network_status.dart' as _i629;
import 'package:flutter_skeleton/core/network/session_events.dart' as _i89;
import 'package:flutter_skeleton/core/storage/app_preferences.dart' as _i860;
import 'package:flutter_skeleton/core/storage/token_storage.dart' as _i164;
import 'package:flutter_skeleton/core/utils/image_file_picker.dart' as _i737;
import 'package:flutter_skeleton/features/admin/data/datasources/category_api.dart'
    as _i1030;
import 'package:flutter_skeleton/features/admin/data/datasources/product_api.dart'
    as _i1067;
import 'package:flutter_skeleton/features/admin/data/datasources/product_variant_api.dart'
    as _i775;
import 'package:flutter_skeleton/features/admin/data/datasources/supplier_api.dart'
    as _i237;
import 'package:flutter_skeleton/features/admin/data/product_import.dart'
    as _i458;
import 'package:flutter_skeleton/features/admin/data/repositories/category_repository_impl.dart'
    as _i474;
import 'package:flutter_skeleton/features/admin/data/repositories/product_repository_impl.dart'
    as _i938;
import 'package:flutter_skeleton/features/admin/data/repositories/product_variant_repository_impl.dart'
    as _i1049;
import 'package:flutter_skeleton/features/admin/data/repositories/supplier_repository_impl.dart'
    as _i593;
import 'package:flutter_skeleton/features/admin/domain/repositories/category_repository.dart'
    as _i88;
import 'package:flutter_skeleton/features/admin/domain/repositories/product_repository.dart'
    as _i195;
import 'package:flutter_skeleton/features/admin/domain/repositories/product_variant_repository.dart'
    as _i987;
import 'package:flutter_skeleton/features/admin/domain/repositories/supplier_repository.dart'
    as _i413;
import 'package:flutter_skeleton/features/admin/domain/usecases/create_category_use_case.dart'
    as _i663;
import 'package:flutter_skeleton/features/admin/domain/usecases/create_product_use_case.dart'
    as _i1051;
import 'package:flutter_skeleton/features/admin/domain/usecases/create_product_variant_use_case.dart'
    as _i767;
import 'package:flutter_skeleton/features/admin/domain/usecases/create_supplier_use_case.dart'
    as _i73;
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_category_use_case.dart'
    as _i770;
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_product_use_case.dart'
    as _i474;
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_product_variant_use_case.dart'
    as _i119;
import 'package:flutter_skeleton/features/admin/domain/usecases/delete_supplier_use_case.dart'
    as _i244;
import 'package:flutter_skeleton/features/admin/domain/usecases/get_admin_product_variants_use_case.dart'
    as _i726;
import 'package:flutter_skeleton/features/admin/domain/usecases/get_categories_use_case.dart'
    as _i745;
import 'package:flutter_skeleton/features/admin/domain/usecases/get_products_use_case.dart'
    as _i695;
import 'package:flutter_skeleton/features/admin/domain/usecases/get_suppliers_use_case.dart'
    as _i990;
import 'package:flutter_skeleton/features/admin/domain/usecases/update_category_use_case.dart'
    as _i371;
import 'package:flutter_skeleton/features/admin/domain/usecases/update_product_use_case.dart'
    as _i973;
import 'package:flutter_skeleton/features/admin/domain/usecases/update_product_variant_use_case.dart'
    as _i919;
import 'package:flutter_skeleton/features/admin/domain/usecases/update_supplier_use_case.dart'
    as _i1046;
import 'package:flutter_skeleton/features/admin/presentation/cubit/admin_product_variant_cubit.dart'
    as _i245;
import 'package:flutter_skeleton/features/admin/presentation/cubit/category_cubit.dart'
    as _i646;
import 'package:flutter_skeleton/features/admin/presentation/cubit/product_cubit.dart'
    as _i318;
import 'package:flutter_skeleton/features/admin/presentation/cubit/supplier_cubit.dart'
    as _i947;
import 'package:flutter_skeleton/features/ai/data/datasources/ai_api.dart'
    as _i838;
import 'package:flutter_skeleton/features/ai/data/repositories/ai_repository_impl.dart'
    as _i1047;
import 'package:flutter_skeleton/features/ai/domain/repositories/ai_repository.dart'
    as _i906;
import 'package:flutter_skeleton/features/ai/domain/usecases/ai_usecases.dart'
    as _i760;
import 'package:flutter_skeleton/features/ai/presentation/shopping_assistant_screen.dart'
    as _i184;
import 'package:flutter_skeleton/features/auth/data/datasources/auth_api.dart'
    as _i949;
import 'package:flutter_skeleton/features/auth/data/password_data.dart'
    as _i157;
import 'package:flutter_skeleton/features/auth/data/repositories/auth_repository_impl.dart'
    as _i755;
import 'package:flutter_skeleton/features/auth/domain/repositories/auth_repository.dart'
    as _i518;
import 'package:flutter_skeleton/features/auth/domain/repositories/password_repository.dart'
    as _i348;
import 'package:flutter_skeleton/features/auth/domain/usecases/login_use_case.dart'
    as _i633;
import 'package:flutter_skeleton/features/auth/domain/usecases/logout_use_case.dart'
    as _i381;
import 'package:flutter_skeleton/features/auth/domain/usecases/persist_session_use_case.dart'
    as _i929;
import 'package:flutter_skeleton/features/auth/domain/usecases/register_use_case.dart'
    as _i235;
import 'package:flutter_skeleton/features/auth/domain/usecases/restore_session_use_case.dart'
    as _i385;
import 'package:flutter_skeleton/features/auth/presentation/password/password_cubits.dart'
    as _i996;
import 'package:flutter_skeleton/features/auth/presentation/session/session_cubit.dart'
    as _i385;
import 'package:flutter_skeleton/features/cart/data/datasources/cart_api.dart'
    as _i628;
import 'package:flutter_skeleton/features/cart/data/repositories/cart_repository_impl.dart'
    as _i658;
import 'package:flutter_skeleton/features/cart/domain/repositories/cart_repository.dart'
    as _i207;
import 'package:flutter_skeleton/features/cart/domain/usecases/add_cart_item_use_case.dart'
    as _i423;
import 'package:flutter_skeleton/features/cart/domain/usecases/delete_cart_item_use_case.dart'
    as _i273;
import 'package:flutter_skeleton/features/cart/domain/usecases/get_cart_use_case.dart'
    as _i1052;
import 'package:flutter_skeleton/features/cart/domain/usecases/update_cart_item_quantity_use_case.dart'
    as _i1002;
import 'package:flutter_skeleton/features/cart/presentation/cubit/cart_cubit.dart'
    as _i307;
import 'package:flutter_skeleton/features/chat/data/datasources/chat_api.dart'
    as _i43;
import 'package:flutter_skeleton/features/chat/data/repositories/chat_repository_impl.dart'
    as _i320;
import 'package:flutter_skeleton/features/chat/domain/repositories/chat_repository.dart'
    as _i998;
import 'package:flutter_skeleton/features/chat/domain/usecases/chat_usecases.dart'
    as _i167;
import 'package:flutter_skeleton/features/chat/presentation/chat/chat_cubit.dart'
    as _i617;
import 'package:flutter_skeleton/features/chat/presentation/chat_hub.dart'
    as _i1003;
import 'package:flutter_skeleton/features/chat/presentation/inbox/conversations_cubit.dart'
    as _i678;
import 'package:flutter_skeleton/features/chat/presentation/quick_replies_screen.dart'
    as _i595;
import 'package:flutter_skeleton/features/chat/quick_replies.dart' as _i543;
import 'package:flutter_skeleton/features/chat/services/chat_socket.dart'
    as _i139;
import 'package:flutter_skeleton/features/checkout/data/datasources/checkout_api.dart'
    as _i458;
import 'package:flutter_skeleton/features/checkout/data/repositories/checkout_repository_impl.dart'
    as _i681;
import 'package:flutter_skeleton/features/checkout/domain/repositories/checkout_repository.dart'
    as _i981;
import 'package:flutter_skeleton/features/checkout/domain/usecases/checkout_usecases.dart'
    as _i176;
import 'package:flutter_skeleton/features/checkout/presentation/address/address_book_screen.dart'
    as _i444;
import 'package:flutter_skeleton/features/checkout/presentation/checkout_cubit.dart'
    as _i1059;
import 'package:flutter_skeleton/features/coins/check_in_card.dart' as _i625;
import 'package:flutter_skeleton/features/coins/coin_wallet.dart' as _i100;
import 'package:flutter_skeleton/features/coins/coins_screen.dart' as _i144;
import 'package:flutter_skeleton/features/compare/compare.dart' as _i479;
import 'package:flutter_skeleton/features/customer/data/datasources/customer_api.dart'
    as _i177;
import 'package:flutter_skeleton/features/customer/data/repositories/customer_repository_impl.dart'
    as _i686;
import 'package:flutter_skeleton/features/customer/domain/repositories/customer_repository.dart'
    as _i258;
import 'package:flutter_skeleton/features/customer/domain/usecases/customer_usecases.dart'
    as _i937;
import 'package:flutter_skeleton/features/customer/presentation/customer_segments_screen.dart'
    as _i341;
import 'package:flutter_skeleton/features/customer/presentation/customers_screen.dart'
    as _i50;
import 'package:flutter_skeleton/features/home/data/banners_data.dart' as _i608;
import 'package:flutter_skeleton/features/home/data/datasources/home_api.dart'
    as _i38;
import 'package:flutter_skeleton/features/home/data/highlights_data.dart'
    as _i220;
import 'package:flutter_skeleton/features/home/data/repositories/home_repository_impl.dart'
    as _i276;
import 'package:flutter_skeleton/features/home/domain/repositories/home_repository.dart'
    as _i275;
import 'package:flutter_skeleton/features/home/domain/usecases/get_categories_use_case.dart'
    as _i602;
import 'package:flutter_skeleton/features/home/domain/usecases/get_products_use_case.dart'
    as _i131;
import 'package:flutter_skeleton/features/home/presentation/banner_management_screen.dart'
    as _i751;
import 'package:flutter_skeleton/features/home/presentation/cubit/home_cubit.dart'
    as _i233;
import 'package:flutter_skeleton/features/home/presentation/widgets/home_banners.dart'
    as _i348;
import 'package:flutter_skeleton/features/home/presentation/widgets/home_highlights.dart'
    as _i1033;
import 'package:flutter_skeleton/features/inventory/data/datasources/inventory_api.dart'
    as _i978;
import 'package:flutter_skeleton/features/inventory/data/repositories/inventory_repository_impl.dart'
    as _i517;
import 'package:flutter_skeleton/features/inventory/domain/repositories/inventory_repository.dart'
    as _i571;
import 'package:flutter_skeleton/features/inventory/domain/usecases/inventory_usecases.dart'
    as _i425;
import 'package:flutter_skeleton/features/inventory/presentation/inventory_screen.dart'
    as _i1025;
import 'package:flutter_skeleton/features/inventory/presentation/purchase_editor_cubit.dart'
    as _i988;
import 'package:flutter_skeleton/features/inventory/presentation/purchase_order_detail_screen.dart'
    as _i15;
import 'package:flutter_skeleton/features/inventory/presentation/purchase_orders_screen.dart'
    as _i797;
import 'package:flutter_skeleton/features/inventory/presentation/stock_history_screen.dart'
    as _i925;
import 'package:flutter_skeleton/features/member/data/datasources/member_api.dart'
    as _i132;
import 'package:flutter_skeleton/features/member/data/repositories/member_repository_impl.dart'
    as _i497;
import 'package:flutter_skeleton/features/member/domain/repositories/member_repository.dart'
    as _i240;
import 'package:flutter_skeleton/features/member/domain/usecases/member_usecases.dart'
    as _i719;
import 'package:flutter_skeleton/features/member/presentation/accounts_screen.dart'
    as _i246;
import 'package:flutter_skeleton/features/member/presentation/members_screen.dart'
    as _i25;
import 'package:flutter_skeleton/features/notification/data/datasources/notification_api.dart'
    as _i687;
import 'package:flutter_skeleton/features/notification/data/repositories/notification_repository_impl.dart'
    as _i407;
import 'package:flutter_skeleton/features/notification/domain/repositories/notification_repository.dart'
    as _i521;
import 'package:flutter_skeleton/features/notification/domain/usecases/notification_usecases.dart'
    as _i106;
import 'package:flutter_skeleton/features/notification/presentation/notification_badge_cubit.dart'
    as _i838;
import 'package:flutter_skeleton/features/notification/presentation/notification_settings_screen.dart'
    as _i707;
import 'package:flutter_skeleton/features/notification/presentation/notifications_screen.dart'
    as _i1045;
import 'package:flutter_skeleton/features/notification/services/background_delivery.dart'
    as _i1067;
import 'package:flutter_skeleton/features/notification/services/deep_link_service.dart'
    as _i756;
import 'package:flutter_skeleton/features/notification/services/notification_events.dart'
    as _i890;
import 'package:flutter_skeleton/features/notification/services/push_service.dart'
    as _i448;
import 'package:flutter_skeleton/features/orders/data/datasources/order_api.dart'
    as _i958;
import 'package:flutter_skeleton/features/orders/data/repositories/order_repository_impl.dart'
    as _i72;
import 'package:flutter_skeleton/features/orders/domain/repositories/order_repository.dart'
    as _i825;
import 'package:flutter_skeleton/features/orders/domain/usecases/order_usecases.dart'
    as _i466;
import 'package:flutter_skeleton/features/orders/presentation/cubit/order_cubit.dart'
    as _i513;
import 'package:flutter_skeleton/features/orders/presentation/screens/create_order_screen.dart'
    as _i617;
import 'package:flutter_skeleton/features/orders/presentation/screens/order_detail_screen.dart'
    as _i260;
import 'package:flutter_skeleton/features/orders/presentation/widgets/internal_note_card.dart'
    as _i554;
import 'package:flutter_skeleton/features/orders/presentation/widgets/reorder_to_cart.dart'
    as _i183;
import 'package:flutter_skeleton/features/product/data/datasources/product_api.dart'
    as _i1043;
import 'package:flutter_skeleton/features/product/data/repositories/product_repository_impl.dart'
    as _i809;
import 'package:flutter_skeleton/features/product/domain/repositories/product_repository.dart'
    as _i564;
import 'package:flutter_skeleton/features/product/domain/usecases/get_product_detail_use_case.dart'
    as _i481;
import 'package:flutter_skeleton/features/product/domain/usecases/get_product_variants_use_case.dart'
    as _i983;
import 'package:flutter_skeleton/features/product/presentation/cubit/product_detail_cubit.dart'
    as _i701;
import 'package:flutter_skeleton/features/product/presentation/cubit/product_variant_cubit.dart'
    as _i363;
import 'package:flutter_skeleton/features/product/presentation/widgets/related_products.dart'
    as _i4;
import 'package:flutter_skeleton/features/product/presentation/widgets/store_coupons.dart'
    as _i813;
import 'package:flutter_skeleton/features/product_images/data/product_image_data.dart'
    as _i193;
import 'package:flutter_skeleton/features/product_images/domain/product_image.dart'
    as _i661;
import 'package:flutter_skeleton/features/product_images/presentation/product_images_cubit.dart'
    as _i525;
import 'package:flutter_skeleton/features/profile/presentation/screens/profile_screen.dart'
    as _i366;
import 'package:flutter_skeleton/features/promotion/data/promotion_data.dart'
    as _i1050;
import 'package:flutter_skeleton/features/promotion/domain/repositories/promotion_repository.dart'
    as _i663;
import 'package:flutter_skeleton/features/promotion/presentation/promotion_cubits.dart'
    as _i107;
import 'package:flutter_skeleton/features/question/data/question_data.dart'
    as _i156;
import 'package:flutter_skeleton/features/question/domain/question.dart'
    as _i65;
import 'package:flutter_skeleton/features/question/presentation/question_cubits.dart'
    as _i666;
import 'package:flutter_skeleton/features/recent/recently_viewed.dart' as _i674;
import 'package:flutter_skeleton/features/referral/referral.dart' as _i923;
import 'package:flutter_skeleton/features/referral/referral_screen.dart'
    as _i490;
import 'package:flutter_skeleton/features/report/data/datasources/report_api.dart'
    as _i283;
import 'package:flutter_skeleton/features/report/data/repositories/report_repository_impl.dart'
    as _i700;
import 'package:flutter_skeleton/features/report/domain/repositories/report_repository.dart'
    as _i1033;
import 'package:flutter_skeleton/features/report/domain/usecases/report_usecases.dart'
    as _i76;
import 'package:flutter_skeleton/features/report/presentation/dashboard_tab.dart'
    as _i702;
import 'package:flutter_skeleton/features/report/presentation/reports_cubit.dart'
    as _i335;
import 'package:flutter_skeleton/features/returns/data/return_data.dart'
    as _i311;
import 'package:flutter_skeleton/features/returns/domain/return_request.dart'
    as _i818;
import 'package:flutter_skeleton/features/returns/presentation/return_cubits.dart'
    as _i501;
import 'package:flutter_skeleton/features/review/data/review_data.dart'
    as _i685;
import 'package:flutter_skeleton/features/review/domain/review.dart' as _i722;
import 'package:flutter_skeleton/features/review/presentation/review_cubits.dart'
    as _i501;
import 'package:flutter_skeleton/features/search/data/search_data.dart'
    as _i954;
import 'package:flutter_skeleton/features/search/domain/search.dart' as _i896;
import 'package:flutter_skeleton/features/search/presentation/screens/search_screen.dart'
    as _i817;
import 'package:flutter_skeleton/features/search/presentation/search_cubits.dart'
    as _i858;
import 'package:flutter_skeleton/features/store/data/datasources/store_api.dart'
    as _i214;
import 'package:flutter_skeleton/features/store/data/repositories/store_repository_impl.dart'
    as _i885;
import 'package:flutter_skeleton/features/store/domain/repositories/store_repository.dart'
    as _i815;
import 'package:flutter_skeleton/features/store/domain/usecases/store_usecases.dart'
    as _i367;
import 'package:flutter_skeleton/features/store/presentation/following_stores_screen.dart'
    as _i613;
import 'package:flutter_skeleton/features/store/presentation/store_approval_detail_screen.dart'
    as _i927;
import 'package:flutter_skeleton/features/store/presentation/store_approvals_screen.dart'
    as _i713;
import 'package:flutter_skeleton/features/store/presentation/store_page_screen.dart'
    as _i345;
import 'package:flutter_skeleton/features/violation/violation_reports.dart'
    as _i506;
import 'package:flutter_skeleton/features/violation/violations_screen.dart'
    as _i427;
import 'package:flutter_skeleton/features/wishlist/wishlist.dart' as _i1034;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    final categoryApiModule = _$CategoryApiModule();
    final adminProductApiModule = _$AdminProductApiModule();
    final adminProductVariantApiModule = _$AdminProductVariantApiModule();
    final supplierApiModule = _$SupplierApiModule();
    final aiApiModule = _$AiApiModule();
    final authApiModule = _$AuthApiModule();
    final passwordApiModule = _$PasswordApiModule();
    final cartApiModule = _$CartApiModule();
    final chatApiModule = _$ChatApiModule();
    final quickReplyApiModule = _$QuickReplyApiModule();
    final checkoutApiModule = _$CheckoutApiModule();
    final coinApiModule = _$CoinApiModule();
    final customerApiModule = _$CustomerApiModule();
    final bannerApiModule = _$BannerApiModule();
    final homeApiModule = _$HomeApiModule();
    final highlightsApiModule = _$HighlightsApiModule();
    final inventoryApiModule = _$InventoryApiModule();
    final memberApiModule = _$MemberApiModule();
    final notificationApiModule = _$NotificationApiModule();
    final orderApiModule = _$OrderApiModule();
    final productApiModule = _$ProductApiModule();
    final productImageApiModule = _$ProductImageApiModule();
    final promotionApiModule = _$PromotionApiModule();
    final questionApiModule = _$QuestionApiModule();
    final referralApiModule = _$ReferralApiModule();
    final reportApiModule = _$ReportApiModule();
    final returnApiModule = _$ReturnApiModule();
    final reviewApiModule = _$ReviewApiModule();
    final searchApiModule = _$SearchApiModule();
    final storeApiModule = _$StoreApiModule();
    final violationApiModule = _$ViolationApiModule();
    final wishlistApiModule = _$WishlistApiModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => appModule.preferences,
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(() => appModule.secureStorage);
    gh.lazySingleton<_i895.Connectivity>(() => appModule.connectivity);
    gh.lazySingleton<_i89.SessionEvents>(
      () => _i89.SessionEvents(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i737.ImageFilePicker>(() => _i737.ImageFilePicker());
    gh.lazySingleton<_i458.SpreadsheetPicker>(() => _i458.SpreadsheetPicker());
    gh.lazySingleton<_i479.CompareList>(() => _i479.CompareList());
    gh.lazySingleton<_i1067.BackgroundDelivery>(
      () => _i1067.BackgroundDelivery(),
    );
    gh.lazySingleton<_i756.DeepLinkService>(() => _i756.DeepLinkService());
    gh.lazySingleton<_i890.NotificationEvents>(
      () => _i890.NotificationEvents(),
    );
    gh.lazySingleton<_i164.TokenStorage>(
      () => _i164.TokenStorage(gh<_i558.FlutterSecureStorage>()),
    );
    gh.lazySingleton<_i629.NetworkStatus>(
      () => _i629.NetworkStatus(gh<_i895.Connectivity>()),
    );
    gh.lazySingleton<_i860.AppPreferences>(
      () => _i860.AppPreferences(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i139.ChatSocket>(
      () => _i139.ChatSocket(gh<_i164.TokenStorage>()),
    );
    gh.lazySingleton<_i896.SearchHistory>(
      () => _i954.SearchHistoryStore(gh<_i860.AppPreferences>()),
    );
    gh.lazySingleton<_i674.RecentlyViewedStore>(
      () => _i674.RecentlyViewedStore(gh<_i860.AppPreferences>()),
    );
    gh.factory<_i858.SearchHistoryCubit>(
      () => _i858.SearchHistoryCubit(gh<_i896.SearchHistory>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => appModule.dio(
        gh<_i164.TokenStorage>(),
        gh<_i89.SessionEvents>(),
        gh<_i629.NetworkStatus>(),
      ),
    );
    gh.lazySingleton<_i674.RecentlyViewedCubit>(
      () => _i674.RecentlyViewedCubit(gh<_i674.RecentlyViewedStore>()),
    );
    gh.lazySingleton<_i458.ProductImportRepository>(
      () => _i458.ProductImportRepositoryImpl(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i128.DioClient>(
      () => appModule.dioClient(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1030.CategoryApi>(
      () => categoryApiModule.categoryApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1067.AdminProductApi>(
      () => adminProductApiModule.adminProductApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i775.AdminProductVariantApi>(
      () =>
          adminProductVariantApiModule.adminProductVariantApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i237.SupplierApi>(
      () => supplierApiModule.supplierApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i838.AiApi>(() => aiApiModule.aiApi(gh<_i361.Dio>()));
    gh.lazySingleton<_i949.AuthApi>(
      () => authApiModule.authApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i157.PasswordApi>(
      () => passwordApiModule.passwordApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i628.CartApi>(
      () => cartApiModule.cartApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i43.ChatApi>(
      () => chatApiModule.chatApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i543.QuickReplyApi>(
      () => quickReplyApiModule.quickReplyApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i458.CheckoutApi>(
      () => checkoutApiModule.checkoutApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i100.CoinApi>(
      () => coinApiModule.coinApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i177.CustomerApi>(
      () => customerApiModule.customerApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i608.BannerApi>(
      () => bannerApiModule.bannerApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i38.HomeApi>(
      () => homeApiModule.homeApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i220.HighlightsApi>(
      () => highlightsApiModule.highlightsApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i978.InventoryApi>(
      () => inventoryApiModule.inventoryApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i132.MemberApi>(
      () => memberApiModule.memberApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i687.NotificationApi>(
      () => notificationApiModule.notificationApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i958.OrderApi>(
      () => orderApiModule.orderApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1043.ProductApi>(
      () => productApiModule.productApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i193.ProductImageApi>(
      () => productImageApiModule.productImageApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1050.PromotionApi>(
      () => promotionApiModule.promotionApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i156.QuestionApi>(
      () => questionApiModule.questionApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i923.ReferralApi>(
      () => referralApiModule.referralApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i283.ReportApi>(
      () => reportApiModule.reportApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i311.ReturnApi>(
      () => returnApiModule.returnApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i685.ReviewApi>(
      () => reviewApiModule.reviewApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i954.SearchApi>(
      () => searchApiModule.searchApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i214.StoreApi>(
      () => storeApiModule.storeApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i506.ViolationApi>(
      () => violationApiModule.violationApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i1034.WishlistApi>(
      () => wishlistApiModule.wishlistApi(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i663.PromotionRepository>(
      () => _i1050.PromotionRepositoryImpl(gh<_i1050.PromotionApi>()),
    );
    gh.lazySingleton<_i518.AuthRepository>(
      () => _i755.AuthRepositoryImpl(
        gh<_i949.AuthApi>(),
        gh<_i128.DioClient>(),
        gh<_i558.FlutterSecureStorage>(),
        gh<_i164.TokenStorage>(),
      ),
    );
    gh.lazySingleton<_i65.QuestionRepository>(
      () => _i156.QuestionRepositoryImpl(gh<_i156.QuestionApi>()),
    );
    gh.lazySingleton<_i258.CustomerRepository>(
      () => _i686.CustomerRepositoryImpl(gh<_i177.CustomerApi>()),
    );
    gh.lazySingleton<_i896.SearchRepository>(
      () => _i954.SearchRepositoryImpl(gh<_i954.SearchApi>()),
    );
    gh.factory<_i858.SearchResultsCubit>(
      () => _i858.SearchResultsCubit(gh<_i896.SearchRepository>()),
    );
    gh.factory<_i345.StoreProductsCubit>(
      () => _i345.StoreProductsCubit(gh<_i896.SearchRepository>()),
    );
    gh.lazySingleton<_i1034.WishlistRepository>(
      () => _i1034.WishlistRepositoryImpl(gh<_i1034.WishlistApi>()),
    );
    gh.lazySingleton<_i571.InventoryRepository>(
      () => _i517.InventoryRepositoryImpl(gh<_i978.InventoryApi>()),
    );
    gh.lazySingleton<_i564.ProductRepository>(
      () => _i809.ProductRepositoryImpl(
        gh<_i1043.ProductApi>(),
        gh<_i128.DioClient>(),
      ),
    );
    gh.factory<_i481.GetProductDetailUseCase>(
      () => _i481.GetProductDetailUseCase(gh<_i564.ProductRepository>()),
    );
    gh.factory<_i983.GetProductVariantsUseCase>(
      () => _i983.GetProductVariantsUseCase(gh<_i564.ProductRepository>()),
    );
    gh.lazySingleton<_i906.AiRepository>(
      () => _i1047.AiRepositoryImpl(gh<_i838.AiApi>()),
    );
    gh.lazySingleton<_i521.NotificationRepository>(
      () => _i407.NotificationRepositoryImpl(gh<_i687.NotificationApi>()),
    );
    gh.lazySingleton<_i818.ReturnRepository>(
      () => _i311.ReturnRepositoryImpl(gh<_i311.ReturnApi>()),
    );
    gh.lazySingleton<_i275.HomeRepository>(
      () => _i276.HomeRepositoryImpl(gh<_i38.HomeApi>(), gh<_i128.DioClient>()),
    );
    gh.lazySingleton<_i100.CoinRepository>(
      () => _i100.CoinRepositoryImpl(gh<_i100.CoinApi>()),
    );
    gh.factory<_i666.ProductQuestionsCubit>(
      () => _i666.ProductQuestionsCubit(gh<_i65.QuestionRepository>()),
    );
    gh.factory<_i666.StoreQuestionsCubit>(
      () => _i666.StoreQuestionsCubit(gh<_i65.QuestionRepository>()),
    );
    gh.lazySingleton<_i987.ProductVariantRepository>(
      () => _i1049.ProductVariantRepositoryImpl(
        gh<_i775.AdminProductVariantApi>(),
        gh<_i128.DioClient>(),
      ),
    );
    gh.lazySingleton<_i88.CategoryRepository>(
      () => _i474.CategoryRepositoryImpl(
        gh<_i1030.CategoryApi>(),
        gh<_i128.DioClient>(),
      ),
    );
    gh.lazySingleton<_i998.ChatRepository>(
      () => _i320.ChatRepositoryImpl(gh<_i43.ChatApi>()),
    );
    gh.lazySingleton<_i207.CartRepository>(
      () =>
          _i658.CartRepositoryImpl(gh<_i628.CartApi>(), gh<_i128.DioClient>()),
    );
    gh.lazySingleton<_i220.HomeHighlightsRepository>(
      () => _i220.HomeHighlightsRepositoryImpl(gh<_i220.HighlightsApi>()),
    );
    gh.lazySingleton<_i923.ReferralRepository>(
      () => _i923.ReferralRepositoryImpl(gh<_i923.ReferralApi>()),
    );
    gh.lazySingleton<_i543.QuickReplyRepository>(
      () => _i543.QuickReplyRepositoryImpl(gh<_i543.QuickReplyApi>()),
    );
    gh.factory<_i106.GetNotificationsPage>(
      () => _i106.GetNotificationsPage(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i106.GetUnreadNotificationCount>(
      () =>
          _i106.GetUnreadNotificationCount(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i106.MarkNotificationRead>(
      () => _i106.MarkNotificationRead(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i106.MarkAllNotificationsRead>(
      () => _i106.MarkAllNotificationsRead(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i106.SendTestPush>(
      () => _i106.SendTestPush(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i106.RegisterPushDevice>(
      () => _i106.RegisterPushDevice(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i106.UnregisterPushDevice>(
      () => _i106.UnregisterPushDevice(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i707.NotificationSettingsCubit>(
      () => _i707.NotificationSettingsCubit(gh<_i521.NotificationRepository>()),
    );
    gh.factory<_i490.ReferralCubit>(
      () => _i490.ReferralCubit(gh<_i923.ReferralRepository>()),
    );
    gh.factory<_i701.ProductDetailCubit>(
      () => _i701.ProductDetailCubit(gh<_i481.GetProductDetailUseCase>()),
    );
    gh.factory<_i363.ProductVariantCubit>(
      () => _i363.ProductVariantCubit(gh<_i983.GetProductVariantsUseCase>()),
    );
    gh.lazySingleton<_i195.ProductRepository>(
      () => _i938.ProductRepositoryImpl(
        gh<_i1067.AdminProductApi>(),
        gh<_i128.DioClient>(),
      ),
    );
    gh.factory<_i625.CheckInCubit>(
      () => _i625.CheckInCubit(gh<_i100.CoinRepository>()),
    );
    gh.factory<_i144.CoinsCubit>(
      () => _i144.CoinsCubit(gh<_i100.CoinRepository>()),
    );
    gh.lazySingleton<_i896.SearchSuggestionRepository>(
      () => _i954.SearchSuggestionRepositoryImpl(gh<_i954.SearchApi>()),
    );
    gh.lazySingleton<_i981.CheckoutRepository>(
      () => _i681.CheckoutRepositoryImpl(gh<_i458.CheckoutApi>()),
    );
    gh.factory<_i633.LoginUseCase>(
      () => _i633.LoginUseCase(gh<_i518.AuthRepository>()),
    );
    gh.factory<_i381.LogoutUseCase>(
      () => _i381.LogoutUseCase(gh<_i518.AuthRepository>()),
    );
    gh.factory<_i929.PersistSessionUseCase>(
      () => _i929.PersistSessionUseCase(gh<_i518.AuthRepository>()),
    );
    gh.factory<_i235.RegisterUseCase>(
      () => _i235.RegisterUseCase(gh<_i518.AuthRepository>()),
    );
    gh.factory<_i385.RestoreSessionUseCase>(
      () => _i385.RestoreSessionUseCase(gh<_i518.AuthRepository>()),
    );
    gh.factory<_i107.PromotionsCubit>(
      () => _i107.PromotionsCubit(gh<_i663.PromotionRepository>()),
    );
    gh.factory<_i107.PromotionFormCubit>(
      () => _i107.PromotionFormCubit(gh<_i663.PromotionRepository>()),
    );
    gh.lazySingleton<_i722.ReviewRepository>(
      () => _i685.ReviewRepositoryImpl(gh<_i685.ReviewApi>()),
    );
    gh.lazySingleton<_i838.NotificationBadgeCubit>(
      () => _i838.NotificationBadgeCubit(
        gh<_i106.GetUnreadNotificationCount>(),
        gh<_i106.GetNotificationsPage>(),
      ),
    );
    gh.factory<_i858.SearchSuggestionsCubit>(
      () =>
          _i858.SearchSuggestionsCubit(gh<_i896.SearchSuggestionRepository>()),
    );
    gh.lazySingleton<_i413.SupplierRepository>(
      () => _i593.SupplierRepositoryImpl(
        gh<_i237.SupplierApi>(),
        gh<_i128.DioClient>(),
      ),
    );
    gh.factory<_i767.CreateProductVariantUseCase>(
      () => _i767.CreateProductVariantUseCase(
        gh<_i987.ProductVariantRepository>(),
      ),
    );
    gh.factory<_i119.DeleteProductVariantUseCase>(
      () => _i119.DeleteProductVariantUseCase(
        gh<_i987.ProductVariantRepository>(),
      ),
    );
    gh.factory<_i726.GetAdminProductVariantsUseCase>(
      () => _i726.GetAdminProductVariantsUseCase(
        gh<_i987.ProductVariantRepository>(),
      ),
    );
    gh.factory<_i919.UpdateProductVariantUseCase>(
      () => _i919.UpdateProductVariantUseCase(
        gh<_i987.ProductVariantRepository>(),
      ),
    );
    gh.factory<_i554.UpdateInternalNote>(
      () => _i554.UpdateInternalNote(gh<_i958.OrderApi>()),
    );
    gh.factory<_i183.ReorderToCart>(
      () => _i183.ReorderToCart(gh<_i958.OrderApi>()),
    );
    gh.factory<_i595.QuickRepliesCubit>(
      () => _i595.QuickRepliesCubit(gh<_i543.QuickReplyRepository>()),
    );
    gh.lazySingleton<_i825.OrderRepository>(
      () => _i72.OrderRepositoryImpl(gh<_i958.OrderApi>(), gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i448.PushService>(
      () => _i448.PushService(
        gh<_i106.RegisterPushDevice>(),
        gh<_i106.UnregisterPushDevice>(),
      ),
    );
    gh.lazySingleton<_i760.AiAvailability>(
      () => _i760.AiAvailability(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.AskShoppingAssistant>(
      () => _i760.AskShoppingAssistant(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.SuggestChatReply>(
      () => _i760.SuggestChatReply(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.GetReportInsights>(
      () => _i760.GetReportInsights(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.WriteProductDescription>(
      () => _i760.WriteProductDescription(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.SuggestReviewReply>(
      () => _i760.SuggestReviewReply(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.SuggestQuestionAnswer>(
      () => _i760.SuggestQuestionAnswer(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.GetReviewDigest>(
      () => _i760.GetReviewDigest(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.GetAiStoreSettings>(
      () => _i760.GetAiStoreSettings(gh<_i906.AiRepository>()),
    );
    gh.factory<_i760.SetAiAutoReply>(
      () => _i760.SetAiAutoReply(gh<_i906.AiRepository>()),
    );
    gh.lazySingleton<_i608.BannerRepository>(
      () => _i608.BannerRepositoryImpl(gh<_i608.BannerApi>()),
    );
    gh.lazySingleton<_i1033.ReportRepository>(
      () => _i700.ReportRepositoryImpl(gh<_i283.ReportApi>(), gh<_i361.Dio>()),
    );
    gh.factory<_i76.GetDashboard>(
      () => _i76.GetDashboard(gh<_i1033.ReportRepository>()),
    );
    gh.factory<_i76.SetRevenueTarget>(
      () => _i76.SetRevenueTarget(gh<_i1033.ReportRepository>()),
    );
    gh.factory<_i76.GetReportBundle>(
      () => _i76.GetReportBundle(gh<_i1033.ReportRepository>()),
    );
    gh.factory<_i76.ExportReport>(
      () => _i76.ExportReport(gh<_i1033.ReportRepository>()),
    );
    gh.factory<_i4.RelatedProductsCubit>(
      () => _i4.RelatedProductsCubit(gh<_i564.ProductRepository>()),
    );
    gh.factory<_i184.ShoppingAssistantCubit>(
      () => _i184.ShoppingAssistantCubit(gh<_i760.AskShoppingAssistant>()),
    );
    gh.lazySingleton<_i661.ProductImageRepository>(
      () => _i193.ProductImageRepositoryImpl(gh<_i193.ProductImageApi>()),
    );
    gh.lazySingleton<_i815.StoreRepository>(
      () => _i885.StoreRepositoryImpl(gh<_i214.StoreApi>()),
    );
    gh.factory<_i525.ProductImagesCubit>(
      () => _i525.ProductImagesCubit(gh<_i661.ProductImageRepository>()),
    );
    gh.factory<_i1051.CreateProductUseCase>(
      () => _i1051.CreateProductUseCase(gh<_i195.ProductRepository>()),
    );
    gh.factory<_i474.DeleteProductUseCase>(
      () => _i474.DeleteProductUseCase(gh<_i195.ProductRepository>()),
    );
    gh.factory<_i695.GetProductsUseCase>(
      () => _i695.GetProductsUseCase(gh<_i195.ProductRepository>()),
    );
    gh.factory<_i973.UpdateProductUseCase>(
      () => _i973.UpdateProductUseCase(gh<_i195.ProductRepository>()),
    );
    gh.lazySingleton<_i506.ViolationRepository>(
      () => _i506.ViolationRepositoryImpl(gh<_i506.ViolationApi>()),
    );
    gh.factory<_i423.AddCartItemUseCase>(
      () => _i423.AddCartItemUseCase(gh<_i207.CartRepository>()),
    );
    gh.factory<_i273.DeleteCartItemUseCase>(
      () => _i273.DeleteCartItemUseCase(gh<_i207.CartRepository>()),
    );
    gh.factory<_i1052.GetCartUseCase>(
      () => _i1052.GetCartUseCase(gh<_i207.CartRepository>()),
    );
    gh.factory<_i1002.UpdateCartItemQuantityUseCase>(
      () => _i1002.UpdateCartItemQuantityUseCase(gh<_i207.CartRepository>()),
    );
    gh.lazySingleton<_i348.PasswordRepository>(
      () => _i157.PasswordRepositoryImpl(
        gh<_i157.PasswordApi>(),
        gh<_i164.TokenStorage>(),
      ),
    );
    gh.factory<_i341.CustomerSegmentsCubit>(
      () => _i341.CustomerSegmentsCubit(gh<_i177.CustomerApi>()),
    );
    gh.factory<_i167.OpenConversation>(
      () => _i167.OpenConversation(gh<_i998.ChatRepository>()),
    );
    gh.factory<_i167.GetConversations>(
      () => _i167.GetConversations(gh<_i998.ChatRepository>()),
    );
    gh.factory<_i167.GetConversation>(
      () => _i167.GetConversation(gh<_i998.ChatRepository>()),
    );
    gh.factory<_i167.GetChatMessages>(
      () => _i167.GetChatMessages(gh<_i998.ChatRepository>()),
    );
    gh.factory<_i167.SendChatMessage>(
      () => _i167.SendChatMessage(gh<_i998.ChatRepository>()),
    );
    gh.factory<_i167.MarkConversationRead>(
      () => _i167.MarkConversationRead(gh<_i998.ChatRepository>()),
    );
    gh.factory<_i167.GetChatUnreadCount>(
      () => _i167.GetChatUnreadCount(gh<_i998.ChatRepository>()),
    );
    gh.lazySingleton<_i240.MemberRepository>(
      () => _i497.MemberRepositoryImpl(gh<_i132.MemberApi>()),
    );
    gh.factory<_i1033.ForYouCubit>(
      () => _i1033.ForYouCubit(
        gh<_i220.HomeHighlightsRepository>(),
        gh<_i674.RecentlyViewedCubit>(),
      ),
    );
    gh.factory<_i751.BannerManagementCubit>(
      () => _i751.BannerManagementCubit(gh<_i608.BannerRepository>()),
    );
    gh.factory<_i348.HomeBannersCubit>(
      () => _i348.HomeBannersCubit(gh<_i608.BannerRepository>()),
    );
    gh.factory<_i937.GetCustomers>(
      () => _i937.GetCustomers(gh<_i258.CustomerRepository>()),
    );
    gh.factory<_i937.SearchCustomers>(
      () => _i937.SearchCustomers(gh<_i258.CustomerRepository>()),
    );
    gh.factory<_i937.CreateCustomer>(
      () => _i937.CreateCustomer(gh<_i258.CustomerRepository>()),
    );
    gh.factory<_i937.UpdateCustomer>(
      () => _i937.UpdateCustomer(gh<_i258.CustomerRepository>()),
    );
    gh.factory<_i937.DeleteCustomer>(
      () => _i937.DeleteCustomer(gh<_i258.CustomerRepository>()),
    );
    gh.factory<_i663.CreateCategoryUseCase>(
      () => _i663.CreateCategoryUseCase(gh<_i88.CategoryRepository>()),
    );
    gh.factory<_i770.DeleteCategoryUseCase>(
      () => _i770.DeleteCategoryUseCase(gh<_i88.CategoryRepository>()),
    );
    gh.factory<_i745.GetCategoriesUseCase>(
      () => _i745.GetCategoriesUseCase(gh<_i88.CategoryRepository>()),
    );
    gh.factory<_i371.UpdateCategoryUseCase>(
      () => _i371.UpdateCategoryUseCase(gh<_i88.CategoryRepository>()),
    );
    gh.factory<_i176.QuoteCheckout>(
      () => _i176.QuoteCheckout(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.PlaceOrder>(
      () => _i176.PlaceOrder(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.GetAddresses>(
      () => _i176.GetAddresses(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.SaveAddress>(
      () => _i176.SaveAddress(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.DeleteAddress>(
      () => _i176.DeleteAddress(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.GetCoupons>(
      () => _i176.GetCoupons(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.CreateVnPayLink>(
      () => _i176.CreateVnPayLink(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.ConfirmVnPay>(
      () => _i176.ConfirmVnPay(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i176.GetPlacedOrder>(
      () => _i176.GetPlacedOrder(gh<_i981.CheckoutRepository>()),
    );
    gh.factory<_i425.GetStock>(
      () => _i425.GetStock(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.GetStockOverview>(
      () => _i425.GetStockOverview(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.AdjustStock>(
      () => _i425.AdjustStock(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.StopTrackingStock>(
      () => _i425.StopTrackingStock(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.GetStockMovements>(
      () => _i425.GetStockMovements(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.GetPurchaseOrders>(
      () => _i425.GetPurchaseOrders(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.GetPurchaseOrder>(
      () => _i425.GetPurchaseOrder(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.SavePurchaseOrder>(
      () => _i425.SavePurchaseOrder(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.ReceivePurchaseOrder>(
      () => _i425.ReceivePurchaseOrder(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.CancelPurchaseOrder>(
      () => _i425.CancelPurchaseOrder(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.DeletePurchaseOrder>(
      () => _i425.DeletePurchaseOrder(gh<_i571.InventoryRepository>()),
    );
    gh.factory<_i425.GetSupplierOptions>(
      () => _i425.GetSupplierOptions(gh<_i571.InventoryRepository>()),
    );
    gh.lazySingleton<_i385.SessionCubit>(
      () => _i385.SessionCubit(
        gh<_i385.RestoreSessionUseCase>(),
        gh<_i381.LogoutUseCase>(),
        gh<_i929.PersistSessionUseCase>(),
        gh<_i89.SessionEvents>(),
      ),
    );
    gh.factory<_i719.GetMyProfile>(
      () => _i719.GetMyProfile(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.SetMyAvatar>(
      () => _i719.SetMyAvatar(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.GetMembers>(
      () => _i719.GetMembers(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.CreateMember>(
      () => _i719.CreateMember(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.UpdateMember>(
      () => _i719.UpdateMember(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.DeleteMember>(
      () => _i719.DeleteMember(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.GetAccounts>(
      () => _i719.GetAccounts(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i719.SetAccountEnabled>(
      () => _i719.SetAccountEnabled(gh<_i240.MemberRepository>()),
    );
    gh.factory<_i15.PurchaseOrderDetailCubit>(
      () => _i15.PurchaseOrderDetailCubit(
        gh<_i425.GetPurchaseOrder>(),
        gh<_i425.ReceivePurchaseOrder>(),
        gh<_i425.CancelPurchaseOrder>(),
        gh<_i425.DeletePurchaseOrder>(),
      ),
    );
    gh.factory<_i813.StoreCouponsCubit>(
      () => _i813.StoreCouponsCubit(gh<_i176.GetCoupons>()),
    );
    gh.factory<_i617.VariantPickerCubit>(
      () => _i617.VariantPickerCubit(
        gh<_i695.GetProductsUseCase>(),
        gh<_i726.GetAdminProductVariantsUseCase>(),
      ),
    );
    gh.factory<_i1034.WishlistProductsCubit>(
      () => _i1034.WishlistProductsCubit(gh<_i1034.WishlistRepository>()),
    );
    gh.factory<_i246.AccountsCubit>(
      () => _i246.AccountsCubit(
        gh<_i719.GetAccounts>(),
        gh<_i719.SetAccountEnabled>(),
      ),
    );
    gh.factory<_i501.ReturnsCubit>(
      () => _i501.ReturnsCubit(gh<_i818.ReturnRepository>()),
    );
    gh.factory<_i501.ReturnDetailCubit>(
      () => _i501.ReturnDetailCubit(gh<_i818.ReturnRepository>()),
    );
    gh.factory<_i678.ConversationsCubit>(
      () => _i678.ConversationsCubit(
        gh<_i167.GetConversations>(),
        gh<_i139.ChatSocket>(),
      ),
    );
    gh.factory<_i367.RegisterStore>(
      () => _i367.RegisterStore(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.GetMyRegistration>(
      () => _i367.GetMyRegistration(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.ResubmitStore>(
      () => _i367.ResubmitStore(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.GetStoreRegistrations>(
      () => _i367.GetStoreRegistrations(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.GetStoreRegistration>(
      () => _i367.GetStoreRegistration(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.ApproveStore>(
      () => _i367.ApproveStore(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.RejectStore>(
      () => _i367.RejectStore(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.SetStoreSuspended>(
      () => _i367.SetStoreSuspended(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.GetMyStore>(
      () => _i367.GetMyStore(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.UpdateMyStore>(
      () => _i367.UpdateMyStore(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.UpdateStorePause>(
      () => _i367.UpdateStorePause(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.UpdateShippingSettings>(
      () => _i367.UpdateShippingSettings(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i367.UpdateStoreImage>(
      () => _i367.UpdateStoreImage(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i613.FollowingStoresCubit>(
      () => _i613.FollowingStoresCubit(gh<_i815.StoreRepository>()),
    );
    gh.factory<_i345.StorePageCubit>(
      () => _i345.StorePageCubit(gh<_i815.StoreRepository>()),
    );
    gh.lazySingleton<_i1003.ChatUnreadCubit>(
      () => _i1003.ChatUnreadCubit(gh<_i167.GetChatUnreadCount>()),
    );
    gh.factory<_i617.CustomerPickerCubit>(
      () => _i617.CustomerPickerCubit(gh<_i937.GetCustomers>()),
    );
    gh.factory<_i797.PurchaseOrdersCubit>(
      () => _i797.PurchaseOrdersCubit(gh<_i425.GetPurchaseOrders>()),
    );
    gh.factory<_i702.PendingStoresCubit>(
      () => _i702.PendingStoresCubit(gh<_i367.GetStoreRegistrations>()),
    );
    gh.factory<_i713.StoreApprovalsCubit>(
      () => _i713.StoreApprovalsCubit(gh<_i367.GetStoreRegistrations>()),
    );
    gh.factory<_i1033.HomeHighlightsCubit>(
      () => _i1033.HomeHighlightsCubit(gh<_i220.HomeHighlightsRepository>()),
    );
    gh.factory<_i602.GetCategoriesUseCase>(
      () => _i602.GetCategoriesUseCase(gh<_i275.HomeRepository>()),
    );
    gh.factory<_i131.GetProductsUseCase>(
      () => _i131.GetProductsUseCase(gh<_i275.HomeRepository>()),
    );
    gh.factory<_i1059.CheckoutCubit>(
      () => _i1059.CheckoutCubit(
        gh<_i176.QuoteCheckout>(),
        gh<_i176.GetAddresses>(),
        gh<_i176.PlaceOrder>(),
      ),
    );
    gh.factory<_i307.CartCubit>(
      () => _i307.CartCubit(
        gh<_i1052.GetCartUseCase>(),
        gh<_i423.AddCartItemUseCase>(),
        gh<_i1002.UpdateCartItemQuantityUseCase>(),
        gh<_i273.DeleteCartItemUseCase>(),
        gh<_i558.FlutterSecureStorage>(),
      ),
    );
    gh.factory<_i245.AdminProductVariantCubit>(
      () => _i245.AdminProductVariantCubit(
        gh<_i726.GetAdminProductVariantsUseCase>(),
        gh<_i767.CreateProductVariantUseCase>(),
        gh<_i919.UpdateProductVariantUseCase>(),
        gh<_i119.DeleteProductVariantUseCase>(),
      ),
    );
    gh.lazySingleton<_i1003.ChatHub>(
      () =>
          _i1003.ChatHub(gh<_i139.ChatSocket>(), gh<_i1003.ChatUnreadCubit>()),
    );
    gh.factory<_i501.ProductReviewsCubit>(
      () => _i501.ProductReviewsCubit(gh<_i722.ReviewRepository>()),
    );
    gh.factory<_i501.ReviewListCubit>(
      () => _i501.ReviewListCubit(gh<_i722.ReviewRepository>()),
    );
    gh.factory<_i501.StoreReviewsCubit>(
      () => _i501.StoreReviewsCubit(gh<_i722.ReviewRepository>()),
    );
    gh.factory<_i646.CategoryCubit>(
      () => _i646.CategoryCubit(
        gh<_i745.GetCategoriesUseCase>(),
        gh<_i663.CreateCategoryUseCase>(),
        gh<_i371.UpdateCategoryUseCase>(),
        gh<_i770.DeleteCategoryUseCase>(),
      ),
    );
    gh.factory<_i702.DashboardCubit>(
      () => _i702.DashboardCubit(
        gh<_i76.GetDashboard>(),
        gh<_i76.SetRevenueTarget>(),
      ),
    );
    gh.factory<_i466.GetOrderUseCase>(
      () => _i466.GetOrderUseCase(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i466.CreateCounterOrderUseCase>(
      () => _i466.CreateCounterOrderUseCase(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i466.UpdateOrderStatusUseCase>(
      () => _i466.UpdateOrderStatusUseCase(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i466.UpdateOrderTrackingUseCase>(
      () => _i466.UpdateOrderTrackingUseCase(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i466.UpdateOrderPaymentUseCase>(
      () => _i466.UpdateOrderPaymentUseCase(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i466.DeleteOrderUseCase>(
      () => _i466.DeleteOrderUseCase(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i513.OrdersCubit>(
      () => _i513.OrdersCubit(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i513.OrderCountsCubit>(
      () => _i513.OrderCountsCubit(gh<_i825.OrderRepository>()),
    );
    gh.factory<_i988.PurchaseEditorCubit>(
      () => _i988.PurchaseEditorCubit(
        gh<_i425.GetSupplierOptions>(),
        gh<_i425.GetPurchaseOrder>(),
        gh<_i425.SavePurchaseOrder>(),
      ),
    );
    gh.factory<_i1045.NotificationsCubit>(
      () => _i1045.NotificationsCubit(
        gh<_i106.GetNotificationsPage>(),
        gh<_i106.MarkNotificationRead>(),
        gh<_i106.MarkAllNotificationsRead>(),
      ),
    );
    gh.factory<_i1025.StockOverviewCubit>(
      () => _i1025.StockOverviewCubit(gh<_i425.GetStockOverview>()),
    );
    gh.factory<_i366.ProfileCubit>(
      () => _i366.ProfileCubit(gh<_i719.GetMyProfile>()),
    );
    gh.factory<_i73.CreateSupplierUseCase>(
      () => _i73.CreateSupplierUseCase(gh<_i413.SupplierRepository>()),
    );
    gh.factory<_i244.DeleteSupplierUseCase>(
      () => _i244.DeleteSupplierUseCase(gh<_i413.SupplierRepository>()),
    );
    gh.factory<_i990.GetSuppliersUseCase>(
      () => _i990.GetSuppliersUseCase(gh<_i413.SupplierRepository>()),
    );
    gh.factory<_i1046.UpdateSupplierUseCase>(
      () => _i1046.UpdateSupplierUseCase(gh<_i413.SupplierRepository>()),
    );
    gh.factory<_i25.MembersCubit>(
      () => _i25.MembersCubit(
        gh<_i719.GetMembers>(),
        gh<_i719.UpdateMember>(),
        gh<_i719.DeleteMember>(),
      ),
    );
    gh.lazySingleton<_i1034.WishlistCubit>(
      () => _i1034.WishlistCubit(
        gh<_i1034.WishlistRepository>(),
        gh<_i385.SessionCubit>(),
      ),
    );
    gh.factory<_i335.ReportsCubit>(
      () => _i335.ReportsCubit(
        gh<_i76.GetReportBundle>(),
        gh<_i76.ExportReport>(),
      ),
    );
    gh.factory<_i925.StockHistoryCubit>(
      () => _i925.StockHistoryCubit(gh<_i425.GetStockMovements>()),
    );
    gh.factory<_i1025.StockListCubit>(
      () => _i1025.StockListCubit(
        gh<_i425.GetStock>(),
        gh<_i425.AdjustStock>(),
        gh<_i425.StopTrackingStock>(),
      ),
    );
    gh.factory<_i318.ProductCubit>(
      () => _i318.ProductCubit(
        gh<_i695.GetProductsUseCase>(),
        gh<_i1051.CreateProductUseCase>(),
        gh<_i973.UpdateProductUseCase>(),
        gh<_i474.DeleteProductUseCase>(),
      ),
    );
    gh.factory<_i233.HomeCubit>(
      () => _i233.HomeCubit(
        gh<_i602.GetCategoriesUseCase>(),
        gh<_i131.GetProductsUseCase>(),
      ),
    );
    gh.factory<_i927.StoreApprovalDetailCubit>(
      () => _i927.StoreApprovalDetailCubit(
        gh<_i367.GetStoreRegistration>(),
        gh<_i367.ApproveStore>(),
        gh<_i367.RejectStore>(),
        gh<_i367.SetStoreSuspended>(),
      ),
    );
    gh.factory<_i444.AddressBookCubit>(
      () => _i444.AddressBookCubit(
        gh<_i176.GetAddresses>(),
        gh<_i176.SaveAddress>(),
        gh<_i176.DeleteAddress>(),
      ),
    );
    gh.factory<_i996.ResetCodeCubit>(
      () => _i996.ResetCodeCubit(gh<_i348.PasswordRepository>()),
    );
    gh.factory<_i996.PasswordCubit>(
      () => _i996.PasswordCubit(gh<_i348.PasswordRepository>()),
    );
    gh.factory<_i427.ViolationsCubit>(
      () => _i427.ViolationsCubit(gh<_i506.ViolationRepository>()),
    );
    gh.factory<_i50.CustomersCubit>(
      () => _i50.CustomersCubit(
        gh<_i937.GetCustomers>(),
        gh<_i937.DeleteCustomer>(),
      ),
    );
    gh.factory<_i260.OrderDetailCubit>(
      () => _i260.OrderDetailCubit(
        gh<_i466.GetOrderUseCase>(),
        gh<_i466.UpdateOrderStatusUseCase>(),
        gh<_i466.UpdateOrderPaymentUseCase>(),
        gh<_i466.DeleteOrderUseCase>(),
        gh<_i466.UpdateOrderTrackingUseCase>(),
      ),
    );
    gh.factory<_i817.SearchCategoriesCubit>(
      () => _i817.SearchCategoriesCubit(gh<_i602.GetCategoriesUseCase>()),
    );
    gh.factory<_i617.ChatCubit>(
      () => _i617.ChatCubit(
        gh<_i167.GetConversation>(),
        gh<_i167.GetChatMessages>(),
        gh<_i167.SendChatMessage>(),
        gh<_i167.MarkConversationRead>(),
        gh<_i139.ChatSocket>(),
        gh<_i1003.ChatHub>(),
      ),
    );
    gh.factory<_i947.SupplierCubit>(
      () => _i947.SupplierCubit(
        gh<_i990.GetSuppliersUseCase>(),
        gh<_i73.CreateSupplierUseCase>(),
        gh<_i1046.UpdateSupplierUseCase>(),
        gh<_i244.DeleteSupplierUseCase>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i441.AppModule {}

class _$CategoryApiModule extends _i1030.CategoryApiModule {}

class _$AdminProductApiModule extends _i1067.AdminProductApiModule {}

class _$AdminProductVariantApiModule
    extends _i775.AdminProductVariantApiModule {}

class _$SupplierApiModule extends _i237.SupplierApiModule {}

class _$AiApiModule extends _i838.AiApiModule {}

class _$AuthApiModule extends _i949.AuthApiModule {}

class _$PasswordApiModule extends _i157.PasswordApiModule {}

class _$CartApiModule extends _i628.CartApiModule {}

class _$ChatApiModule extends _i43.ChatApiModule {}

class _$QuickReplyApiModule extends _i543.QuickReplyApiModule {}

class _$CheckoutApiModule extends _i458.CheckoutApiModule {}

class _$CoinApiModule extends _i100.CoinApiModule {}

class _$CustomerApiModule extends _i177.CustomerApiModule {}

class _$BannerApiModule extends _i608.BannerApiModule {}

class _$HomeApiModule extends _i38.HomeApiModule {}

class _$HighlightsApiModule extends _i220.HighlightsApiModule {}

class _$InventoryApiModule extends _i978.InventoryApiModule {}

class _$MemberApiModule extends _i132.MemberApiModule {}

class _$NotificationApiModule extends _i687.NotificationApiModule {}

class _$OrderApiModule extends _i958.OrderApiModule {}

class _$ProductApiModule extends _i1043.ProductApiModule {}

class _$ProductImageApiModule extends _i193.ProductImageApiModule {}

class _$PromotionApiModule extends _i1050.PromotionApiModule {}

class _$QuestionApiModule extends _i156.QuestionApiModule {}

class _$ReferralApiModule extends _i923.ReferralApiModule {}

class _$ReportApiModule extends _i283.ReportApiModule {}

class _$ReturnApiModule extends _i311.ReturnApiModule {}

class _$ReviewApiModule extends _i685.ReviewApiModule {}

class _$SearchApiModule extends _i954.SearchApiModule {}

class _$StoreApiModule extends _i214.StoreApiModule {}

class _$ViolationApiModule extends _i506.ViolationApiModule {}

class _$WishlistApiModule extends _i1034.WishlistApiModule {}
