import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../../domain/entities/member.dart';
import '../../domain/repositories/member_repository.dart';
import '../datasources/member_api.dart';
import '../models/member_model.dart';
import '../../../../core/utils/image_file_picker.dart';

@LazySingleton(as: MemberRepository)
class MemberRepositoryImpl implements MemberRepository {
  MemberRepositoryImpl(this._api);

  final MemberApi _api;

  @override
  Future<Member> me() async => (await _api.me()).parse(MemberModel.fromJson);

  @override
  Future<Member> setAvatar(PickedImage? image) async => (image == null
          ? await _api.removeAvatar()
          : await _api.updateAvatar([MultipartFile.fromBytes(image.bytes, filename: image.name)]))
      .parse(MemberModel.fromJson);

  @override
  Future<List<Member>> members() async =>
      (await _api.members()).parseList(MemberModel.fromJson);

  @override
  Future<Member> create(NewMember member) async =>
      (await _api.create(member.toJson())).parse(MemberModel.fromJson);

  @override
  Future<Member> update(
    int id, {
    String? fullName,
    String? email,
    String? phone,
    bool? enabled,
  }) async =>
      (await _api.update(id, {
        if (fullName != null) 'fullName': fullName,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (enabled != null) 'enabled': enabled,
      }))
          .parse(MemberModel.fromJson);

  @override
  Future<void> delete(int id) async => (await _api.delete(id)).ensureSuccess();

  @override
  Future<Paged<Member>> accounts({
    Role? role,
    String? keyword,
    required int page,
    required int size,
  }) async {
    final text = keyword?.trim();
    return (await _api.accounts(role?.value, text == null || text.isEmpty ? null : text, page, size))
        .parsePage(MemberModel.fromJson);
  }

  @override
  Future<Member> setAccountEnabled(int id, bool enabled) async =>
      (await _api.setEnabled(id, {'enabled': enabled})).parse(MemberModel.fromJson);
}
