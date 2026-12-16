import '../../../../core/network/paged.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/customer_api.dart';
import '../models/customer_model.dart';

@LazySingleton(as: CustomerRepository)
class CustomerRepositoryImpl implements CustomerRepository {
  CustomerRepositoryImpl(this._api);

  final CustomerApi _api;

  @override
  Future<List<Customer>> customers() async =>
      (await _api.customers()).parseList(CustomerModel.fromJson);

  @override
  Future<Paged<Customer>> customersPage({String? keyword, required int page, required int size}) async =>
      (await _api.page(keyword == null || keyword.trim().isEmpty ? null : keyword.trim(), page, size))
          .parsePage(CustomerModel.fromJson);

  @override
  Future<List<Customer>> search(String phone) async =>
      (await _api.search(phone.trim())).parseList(CustomerModel.fromJson);

  @override
  Future<Customer> create(CustomerInput input) async =>
      (await _api.create(input.toJson())).parse(CustomerModel.fromJson);

  @override
  Future<Customer> update(int id, CustomerInput input) async =>
      (await _api.update(id, input.toJson())).parse(CustomerModel.fromJson);

  @override
  Future<void> delete(int id) async => (await _api.delete(id)).ensureSuccess();
}
