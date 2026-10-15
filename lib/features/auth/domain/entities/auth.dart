import '../../../store/domain/entities/store.dart';
import '../../data/models/user_response.dart';

class AuthResponse {
  bool? authenticated;
  String? accessToken;
  String? refreshToken;
  String? role;
  User? user;
  Store? store;

  AuthResponse({
    this.authenticated,
    this.accessToken,
    this.refreshToken,
    this.role,
    this.user,
    this.store,
  });
}
