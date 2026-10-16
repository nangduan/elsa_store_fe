import 'package:injectable/injectable.dart';

import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/paged.dart';
import '../../../../core/utils/image_file_picker.dart';
import '../entities/store.dart';
import '../repositories/store_repository.dart';

@injectable
class RegisterStore {
  const RegisterStore(this._repository);

  final StoreRepository _repository;

  Future<Store> call({
    required String username,
    required String password,
    required StoreDetails details,
  }) =>
      _repository.register(username: username, password: password, details: details);
}

@injectable
class GetMyRegistration {
  const GetMyRegistration(this._repository);

  final StoreRepository _repository;

  Future<Store> call() => _repository.myRegistration();
}

@injectable
class ResubmitStore {
  const ResubmitStore(this._repository);

  final StoreRepository _repository;

  Future<Store> call(StoreDetails details) => _repository.resubmit(details);
}

@injectable
class GetStoreRegistrations {
  const GetStoreRegistrations(this._repository);

  final StoreRepository _repository;

  Future<Paged<Store>> call({
    ApprovalStatus? status,
    required int page,
    required int size,
  }) =>
      _repository.registrations(status: status, page: page, size: size);
}

@injectable
class GetStoreRegistration {
  const GetStoreRegistration(this._repository);

  final StoreRepository _repository;

  Future<Store> call(int id) => _repository.registration(id);
}

@injectable
class ApproveStore {
  const ApproveStore(this._repository);

  final StoreRepository _repository;

  Future<Store> call(int id) => _repository.approve(id);
}

@injectable
class RejectStore {
  const RejectStore(this._repository);

  final StoreRepository _repository;

  Future<Store> call(int id, String reason) => _repository.reject(id, reason);
}

/// ADMIN đình chỉ ([reason] khác null) hoặc mở lại cửa hàng.
@injectable
class SetStoreSuspended {
  const SetStoreSuspended(this._repository);

  final StoreRepository _repository;

  Future<Store> call(int id, {String? reason}) =>
      reason == null ? _repository.reinstate(id) : _repository.suspend(id, reason);
}

@injectable
class GetMyStore {
  const GetMyStore(this._repository);

  final StoreRepository _repository;

  Future<Store> call() => _repository.myStore();
}

@injectable
class UpdateMyStore {
  const UpdateMyStore(this._repository);

  final StoreRepository _repository;

  Future<Store> call({
    required String name,
    String? description,
    String? email,
    String? phone,
    String? address,
  }) =>
      _repository.updateMyStore(
        name: name,
        description: description,
        email: email,
        phone: phone,
        address: address,
      );
}

@injectable
class UpdateStorePause {
  const UpdateStorePause(this._repository);

  final StoreRepository _repository;

  Future<Store> call({required bool paused, String? note}) => _repository.updatePause(paused: paused, note: note);
}

@injectable
class UpdateShippingSettings {
  const UpdateShippingSettings(this._repository);

  final StoreRepository _repository;

  Future<Store> call({required double shippingFee, double? freeShippingThreshold}) =>
      _repository.updateShipping(shippingFee: shippingFee, freeShippingThreshold: freeShippingThreshold);
}

/// Đổi ([image] khác null) hoặc gỡ ảnh đại diện cửa hàng.
@injectable
class UpdateStoreImage {
  const UpdateStoreImage(this._repository);

  final StoreRepository _repository;

  Future<Store> call(PickedImage? image) => image == null ? _repository.removeImage() : _repository.updateImage(image);
}
