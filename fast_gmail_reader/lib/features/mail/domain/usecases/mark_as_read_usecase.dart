import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/mail_repository.dart';

class MarkAsReadUseCase implements UseCase<void, String> {
  final MailRepository repository;

  MarkAsReadUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(String id) async {
    return await repository.markAsRead(id);
  }
}
