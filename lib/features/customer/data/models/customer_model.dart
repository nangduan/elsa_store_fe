import '../../../../core/network/json_reader.dart';
import '../../domain/entities/customer.dart';

abstract final class CustomerModel {
  static Customer fromJson(Json json) => Customer(
        id: json.integer('id'),
        userId: json.intOrNull('userId'),
        fullName: json.str('fullName'),
        phone: json.strOrNull('phone'),
        email: json.strOrNull('email'),
      );
}
