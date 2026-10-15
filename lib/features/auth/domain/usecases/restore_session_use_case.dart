import 'package:injectable/injectable.dart';

import '../entities/session.dart';
import '../repositories/auth_repository.dart';

@injectable
class RestoreSessionUseCase {
  final AuthRepository repository;
  RestoreSessionUseCase(this.repository);

  Future<Session?> call() => repository.restoreSession();
}
