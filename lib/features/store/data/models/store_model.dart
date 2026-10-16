import '../../../../core/enums/app_enums.dart';
import '../../../../core/network/json_reader.dart';
import '../../domain/entities/store.dart';

/// JSON `StoreResponse` ↔ [Store].
abstract final class StoreModel {
  static Store fromJson(Json json) => Store(
        id: json.integer('id'),
        name: json.str('name'),
        description: json.strOrNull('description'),
        imageUrl: json.strOrNull('imageUrl'),
        ownerName: json.strOrNull('ownerName'),
        email: json.strOrNull('email'),
        phone: json.strOrNull('phone'),
        address: json.strOrNull('address'),
        approvalStatus: ApprovalStatus.parse(json.strOrNull('approvalStatus')),
        rejectionReason: json.strOrNull('rejectionReason'),
        submittedAt: json.dateTime('submittedAt'),
        reviewedAt: json.dateTime('reviewedAt'),
        ownerUsername: json.strOrNull('ownerUsername'),
        shippingFee: json.decimal('shippingFee'),
        freeShippingThreshold: json.doubleOrNull('freeShippingThreshold'),
        paused: json.flag('paused'),
        pauseNote: json.strOrNull('pauseNote'),
        ratingAverage: json.doubleOrNull('ratingAverage'),
        ratingCount: json.integer('ratingCount'),
        productCount: json.integer('productCount'),
        soldCount: json.integer('soldCount'),
        followerCount: json.integer('followerCount'),
        following: json.boolOrNull('following'),
        suspended: json.flag('suspended'),
        suspendReason: json.strOrNull('suspendReason'),
        suspendedAt: json.dateTime('suspendedAt'),
      );

  /// Lưu cục bộ để khôi phục phiên (không có mật khẩu hay token).
  static Json toJson(Store store) => {
        'id': store.id,
        'name': store.name,
        'description': store.description,
        'imageUrl': store.imageUrl,
        'ownerName': store.ownerName,
        'email': store.email,
        'phone': store.phone,
        'address': store.address,
        'approvalStatus': store.approvalStatus.value,
        'rejectionReason': store.rejectionReason,
        'submittedAt': store.submittedAt?.toIso8601String(),
        'reviewedAt': store.reviewedAt?.toIso8601String(),
        'ownerUsername': store.ownerUsername,
        'shippingFee': store.shippingFee,
        'freeShippingThreshold': store.freeShippingThreshold,
        'paused': store.paused,
        'pauseNote': store.pauseNote,
      };
}
