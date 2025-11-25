import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/email_message.dart';

abstract class MailRepository {
  Future<Either<Failure, List<EmailMessage>>> getEmails({String? nextPageToken});
  Future<Either<Failure, void>> markAsRead(String id);
  Future<Either<Failure, void>> markAsImportant(String id);
  Future<Either<Failure, void>> undoMarkAsRead(String id);
  Future<Either<Failure, void>> undoMarkAsImportant(String id);
}
