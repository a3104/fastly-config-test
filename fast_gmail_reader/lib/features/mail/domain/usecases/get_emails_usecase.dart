import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/email_message.dart';
import '../repositories/mail_repository.dart';

class GetEmailsUseCase implements UseCase<List<EmailMessage>, String?> {
  final MailRepository repository;

  GetEmailsUseCase(this.repository);

  @override
  Future<Either<Failure, List<EmailMessage>>> call(String? nextPageToken) async {
    return await repository.getEmails(nextPageToken: nextPageToken);
  }
}
