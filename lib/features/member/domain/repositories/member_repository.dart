import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../entities/member.dart';

abstract interface class MemberRepository {
  Future<Member> me();

  Future<List<Member>> members();

  Future<Member> create(NewMember member);

  Future<Member> update(int id, {String? fullName, String? email, String? phone, bool? enabled});

  Future<void> delete(int id);

  Future<Paged<Member>> accounts({Role? role, required int page, required int size});

  Future<Member> setAccountEnabled(int id, bool enabled);
}
