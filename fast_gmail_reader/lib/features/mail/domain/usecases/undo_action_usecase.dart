import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/mail_repository.dart';

class UndoActionUseCase implements UseCase<void, UndoParams> {
  final MailRepository repository;

  UndoActionUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(UndoParams params) async {
    if (params.action == UndoType.markAsRead) {
      return await repository.undoMarkAsRead(params.id);
    } else {
      return await repository.undoMarkAsImportant(params.id);
    }
  }
}

enum UndoType { markAsRead, markAsImportant }

class UndoParams {
  final String id;
  final UndoType action;

  UndoParams(this.id, this.action);
}
