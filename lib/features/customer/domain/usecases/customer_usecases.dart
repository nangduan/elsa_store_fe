import '../../../../core/network/paged.dart';
import 'package:injectable/injectable.dart';

import '../entities/customer.dart';
import '../repositories/customer_repository.dart';

@injectable
class GetCustomers {
  const GetCustomers(this._repository);

  final CustomerRepository _repository;

  Future<List<Customer>> call() => _repository.customers();

  /// Một trang khách, tìm trên máy chủ.
  Future<Paged<Customer>> page({String? keyword, required int page, int size = 20}) =>
      _repository.customersPage(keyword: keyword, page: page, size: size);
}

@injectable
class SearchCustomers {
  const SearchCustomers(this._repository);

  final CustomerRepository _repository;

  Future<List<Customer>> call(String phone) => _repository.search(phone);
}

@injectable
class CreateCustomer {
  const CreateCustomer(this._repository);

  final CustomerRepository _repository;

  Future<Customer> call(CustomerInput input) => _repository.create(input);
}

@injectable
class UpdateCustomer {
  const UpdateCustomer(this._repository);

  final CustomerRepository _repository;

  Future<Customer> call(int id, CustomerInput input) => _repository.update(id, input);
}

@injectable
class DeleteCustomer {
  const DeleteCustomer(this._repository);

  final CustomerRepository _repository;

  Future<void> call(int id) => _repository.delete(id);
}
