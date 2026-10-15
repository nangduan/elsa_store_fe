import '../entities/customer.dart';

abstract interface class CustomerRepository {
  Future<List<Customer>> customers();

  Future<List<Customer>> search(String phone);

  Future<Customer> create(CustomerInput input);

  Future<Customer> update(int id, CustomerInput input);

  Future<void> delete(int id);
}
