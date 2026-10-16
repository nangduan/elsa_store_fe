import 'package:injectable/injectable.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../entities/member.dart';
import '../repositories/member_repository.dart';
import '../../../../core/utils/image_file_picker.dart';

@injectable
class GetMyProfile {
  const GetMyProfile(this._repository);

  final MemberRepository _repository;

  Future<Member> call() => _repository.me();
}

/// Đổi hoặc gỡ ảnh đại diện của chính mình.
@injectable
class SetMyAvatar {
  const SetMyAvatar(this._repository);

  final MemberRepository _repository;

  Future<Member> call(PickedImage? image) => _repository.setAvatar(image);
}

@injectable
class GetMembers {
  const GetMembers(this._repository);

  final MemberRepository _repository;

  Future<List<Member>> call() => _repository.members();
}

@injectable
class CreateMember {
  const CreateMember(this._repository);

  final MemberRepository _repository;

  Future<Member> call(NewMember member) => _repository.create(member);
}

@injectable
class UpdateMember {
  const UpdateMember(this._repository);

  final MemberRepository _repository;

  Future<Member> call(int id, {String? fullName, String? email, String? phone, bool? enabled}) =>
      _repository.update(id, fullName: fullName, email: email, phone: phone, enabled: enabled);
}

@injectable
class DeleteMember {
  const DeleteMember(this._repository);

  final MemberRepository _repository;

  Future<void> call(int id) => _repository.delete(id);
}

@injectable
class GetAccounts {
  const GetAccounts(this._repository);

  final MemberRepository _repository;

  Future<Paged<Member>> call({Role? role, String? keyword, required int page, required int size}) =>
      _repository.accounts(role: role, keyword: keyword, page: page, size: size);
}

@injectable
class SetAccountEnabled {
  const SetAccountEnabled(this._repository);

  final MemberRepository _repository;

  Future<Member> call(int id, bool enabled) => _repository.setAccountEnabled(id, enabled);
}
