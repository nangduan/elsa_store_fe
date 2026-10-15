import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../di/injector.dart';

import '../enums/app_enums.dart';

class FlutterStoreCore {
  static final FlutterSecureStorage _storage = getIt<FlutterSecureStorage>();

  static Future<int?> readUserId() async {
    final raw = await _storage.read(key: AppConstants.userId);
    if (raw == null) return null;
    return int.tryParse(raw);
  }

  static Future<Role> readRole() async {
    final raw = await _storage.read(key: AppConstants.role);
    return Role.fromString(raw);
  }
}
