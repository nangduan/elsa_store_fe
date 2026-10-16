import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../entities/member.dart';
import '../../../../core/utils/image_file_picker.dart';

abstract interface class MemberRepository {
  Future<Member> me();

  /// Đổi ([image] khác null) hoặc gỡ ảnh đại diện của chính mình.
  Future<Member> setAvatar(PickedImage? image);

  Future<List<Member>> members();

  Future<Member> create(NewMember member);

  Future<Member> update(int id, {String? fullName, String? email, String? phone, bool? enabled});

  Future<void> delete(int id);

  /// ADMIN: [keyword] tìm trong tên đăng nhập, họ tên, email, SĐT.
  Future<Paged<Member>> accounts({Role? role, String? keyword, required int page, required int size});

  Future<Member> setAccountEnabled(int id, bool enabled);
}
