import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../../domain/entities/store.dart';
import '../../domain/repositories/store_repository.dart';
import '../datasources/store_api.dart';
import '../models/store_model.dart';

@LazySingleton(as: StoreRepository)
class StoreRepositoryImpl implements StoreRepository {
  StoreRepositoryImpl(this._api);

  final StoreApi _api;

  @override
  Future<Store> register({
    required String username,
    required String password,
    required StoreDetails details,
  }) async =>
      (await _api.register({
        'username': username.trim(),
        'password': password,
        ...details.toJson(),
      }))
          .parse(StoreModel.fromJson);

  @override
  Future<Store> myRegistration() async =>
      (await _api.myRegistration()).parse(StoreModel.fromJson);

  @override
  Future<Store> resubmit(StoreDetails details) async =>
      (await _api.resubmit(details.toJson())).parse(StoreModel.fromJson);

  @override
  Future<Paged<Store>> registrations({
    ApprovalStatus? status,
    required int page,
    required int size,
  }) async =>
      (await _api.registrations(status?.value, page, size))
          .parsePage(StoreModel.fromJson);

  @override
  Future<Store> registration(int id) async =>
      (await _api.registration(id)).parse(StoreModel.fromJson);

  @override
  Future<Store> approve(int id) async =>
      (await _api.approve(id)).parse(StoreModel.fromJson);

  @override
  Future<Store> reject(int id, String reason) async =>
      (await _api.reject(id, {'reason': reason.trim()})).parse(StoreModel.fromJson);

  @override
  Future<Store> suspend(int id, String reason) async =>
      (await _api.suspend(id, {'reason': reason.trim()})).parse(StoreModel.fromJson);

  @override
  Future<Store> reinstate(int id) async => (await _api.reinstate(id)).parse(StoreModel.fromJson);

  @override
  Future<Store> myStore() async =>
      (await _api.myStore()).parse(StoreModel.fromJson);

  @override
  Future<Store> publicStore(int id) async => (await _api.publicStore(id)).parse(StoreModel.fromJson);

  @override
  Future<Store> setFollowing(int id, {required bool follow}) async =>
      (follow ? await _api.follow(id) : await _api.unfollow(id)).parse(StoreModel.fromJson);

  @override
  Future<Paged<Store>> following({required int page, required int size}) async =>
      (await _api.following(page, size)).parsePage(StoreModel.fromJson);

  @override
  Future<Store> updateMyStore({
    required String name,
    String? description,
    String? email,
    String? phone,
    String? address,
  }) async =>
      (await _api.updateMyStore({
        'name': name.trim(),
        'description': description?.trim(),
        'email': email?.trim(),
        'phone': phone?.trim(),
        'address': address?.trim(),
      }))
          .parse(StoreModel.fromJson);

  @override
  Future<Store> updatePause({required bool paused, String? note}) async =>
      (await _api.updatePause({'paused': paused, 'note': note?.trim()})).parse(StoreModel.fromJson);

  @override
  Future<Store> updateShipping({required double shippingFee, double? freeShippingThreshold}) async =>
      (await _api.updateShipping({'shippingFee': shippingFee, 'freeShippingThreshold': freeShippingThreshold}))
          .parse(StoreModel.fromJson);

  @override
  Future<Store> updateImage(PickedImage image) async =>
      (await _api.updateImage([MultipartFile.fromBytes(image.bytes, filename: image.name)])).parse(StoreModel.fromJson);

  @override
  Future<Store> removeImage() async => (await _api.removeImage()).parse(StoreModel.fromJson);
}
