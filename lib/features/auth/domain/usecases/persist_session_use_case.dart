import 'package:injectable/injectable.dart';

import '../entities/session.dart';
import '../repositories/auth_repository.dart';

@injectable
class PersistSessionUseCase {
  final AuthRepository repository;
  PersistSessionUseCase(this.repository);

  Future<void> call(Session session) => repository.saveSession(session);
}
