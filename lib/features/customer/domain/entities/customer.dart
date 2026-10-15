import 'package:equatable/equatable.dart';

/// Khách hàng của cửa hàng: khách có tài khoản đã mua ở cửa hàng, hoặc khách vãng lai nhân viên tạo tại quầy.
class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.fullName,
    this.userId,
    this.phone,
    this.email,
  });

  final int id;
  final String fullName;
  final String? phone;
  final String? email;

  /// Khách có tài khoản đăng nhập; khách vãng lai thì trống.
  final int? userId;

  bool get hasAccount => userId != null;

  String get title => fullName.trim().isEmpty ? (phone ?? 'Khách lẻ') : fullName.trim();

  @override
  List<Object?> get props => [id, fullName, phone, email, userId];
}

/// Dữ liệu tạo / sửa khách hàng.
class CustomerInput extends Equatable {
  const CustomerInput({required this.fullName, required this.phone, this.email});

  final String fullName;
  final String phone;
  final String? email;

  Map<String, dynamic> toJson() => {
        'fullName': fullName.trim(),
        'phone': phone.trim(),
        if ((email ?? '').trim().isNotEmpty) 'email': email!.trim(),
      };

  @override
  List<Object?> get props => [fullName, phone, email];
}
