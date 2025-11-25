import 'package:dartz/dartz.dart';
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/gmail/v1.dart' as gmail;
import 'package:googleapis_auth/googleapis_auth.dart' as auth;

import '../../../../core/error/failures.dart';
import '../../domain/entities/email_message.dart';
import '../../domain/repositories/mail_repository.dart';
import '../models/email_model.dart';

class MailRepositoryImpl implements MailRepository {
  final GoogleSignIn _googleSignIn;
  gmail.GmailApi? _gmailApi;

  MailRepositoryImpl(this._googleSignIn);

  Future<gmail.GmailApi> _getGmailApi() async {
    if (_gmailApi != null) return _gmailApi!;
    final authClient = await _googleSignIn.authenticatedClient();
    if (authClient == null) {
      throw Exception('Not authenticated');
    }
    _gmailApi = gmail.GmailApi(authClient);
    return _gmailApi!;
  }

  @override
  Future<Either<Failure, List<EmailMessage>>> getEmails({String? nextPageToken}) async {
    try {
      final api = await _getGmailApi();
      // Filter for primary inbox and exclude social/promotions if possible
      // LabelIds: INBOX. Category: PRIMARY.
      // We want Main and New (Updates?) only.
      // 'CATEGORY_PERSONAL' is usually main. 'CATEGORY_UPDATES'.
      // We explicitly exclude CATEGORY_SOCIAL and CATEGORY_PROMOTIONS.
      // Note: Gmail API filters are string based "q" parameter.
      // "category:primary OR category:updates"

      final response = await api.users.messages.list(
        'me',
        q: 'category:primary OR category:updates -label:TRASH',
        pageToken: nextPageToken,
        maxResults: 20, // Fetch 20 at a time
      );

      if (response.messages == null || response.messages!.isEmpty) {
        return const Right([]);
      }

      // Batch fetch details
      // In a real optimized app, we would use batch requests.
      // googleapis dart package supports batch?
      // It seems strictly speaking standard googleapis package doesn't support batch easily in a strongly typed way without some work.
      // We will do parallel futures.

      final futures = response.messages!.map((m) => api.users.messages.get('me', m.id!, format: 'full')).toList();
      final messagesDetails = await Future.wait(futures);

      final emails = messagesDetails.map((m) => EmailModel.fromGmailMessage(m)).toList();

      return Right(emails);
    } catch (e) {
      debugPrint('Error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String id) async {
    try {
      final api = await _getGmailApi();
      final request = gmail.BatchModifyMessagesRequest(
        ids: [id],
        removeLabelIds: ['UNREAD'],
      );
      await api.users.messages.batchModify(request, 'me');
      return const Right(null);
    } catch (e) {
      debugPrint('Error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsImportant(String id) async {
    try {
      final api = await _getGmailApi();
       // Mark as important AND keep UNREAD (or ensure it is unread?)
       // Requirement: "important label, keep unread, next"
       // So we add IMPORTANT. We don't remove UNREAD.
      final request = gmail.BatchModifyMessagesRequest(
        ids: [id],
        addLabelIds: ['IMPORTANT'],
      );
      await api.users.messages.batchModify(request, 'me');
      return const Right(null);
    } catch (e) {
      debugPrint('Error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> undoMarkAsRead(String id) async {
    try {
      final api = await _getGmailApi();
      // Add UNREAD back
      final request = gmail.BatchModifyMessagesRequest(
        ids: [id],
        addLabelIds: ['UNREAD'],
      );
      await api.users.messages.batchModify(request, 'me');
      return const Right(null);
    } catch (e) {
      debugPrint('Error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> undoMarkAsImportant(String id) async {
    try {
      final api = await _getGmailApi();
      // Remove IMPORTANT
      final request = gmail.BatchModifyMessagesRequest(
        ids: [id],
        removeLabelIds: ['IMPORTANT'],
      );
      await api.users.messages.batchModify(request, 'me');
      return const Right(null);
    } catch (e) {
      debugPrint('Error: $e');
      return Left(ServerFailure(e.toString()));
    }
  }
}
