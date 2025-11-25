import 'package:equatable/equatable.dart';

class EmailMessage extends Equatable {
  final String id;
  final String threadId;
  final String subject;
  final String snippet;
  final String sender;
  final DateTime date;
  final bool isRead;
  final bool isImportant;
  final String body; // Could be HTML or plain text

  const EmailMessage({
    required this.id,
    required this.threadId,
    required this.subject,
    required this.snippet,
    required this.sender,
    required this.date,
    required this.isRead,
    required this.isImportant,
    required this.body,
  });

  @override
  List<Object?> get props => [id, threadId, subject, snippet, sender, date, isRead, isImportant, body];
}
