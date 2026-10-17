import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:requests_inspector/requests_inspector.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/di/injector.dart';
import 'features/auth/presentation/session/session_cubit.dart';
import 'features/notification/services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('vi');
  // Xác định emulator hay điện thoại thật để chọn địa chỉ BE, trước khi DI dựng Dio.
  await AppConfig.init();
  await configureDependencies();
  // Chưa cấu hình Firebase thì thông báo đẩy tự tắt, app vẫn chạy bình thường.
  await getIt<PushService>().init();
  // Web có thể mở thẳng một màn sâu (tải lại trang ở /reports…) mà không qua màn chào: khôi phục phiên trước để màn đó
  // biết ngay ai đang đăng nhập. Điện thoại luôn qua màn chào nên không cần.
  if (kIsWeb) await getIt<SessionCubit>().restore();
  runApp(
    // Trình xem request chỉ bật ở bản debug. Điện thoại: lắc máy hoặc nhấn giữ
    // màn hình; web/desktop: nhấn giữ màn hình. Request được ghi nhờ
    // `RequestsInspectorInterceptor` gắn trong `AppModule.dio`.
    const RequestsInspector(
      enabled: kDebugMode,
      hideInspectorBanner: true,
      child: ElsaStoreApp(),
    ),
  );
}
