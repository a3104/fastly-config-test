import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:googleapis/gmail/v1.dart' as gmail;
import '../../domain/entities/email_message.dart';

class EmailModel extends EmailMessage {
  const EmailModel({
    required String id,
    required String threadId,
    required String subject,
    required String snippet,
    required String sender,
    required DateTime date,
    required bool isRead,
    required bool isImportant,
    required String body,
  }) : super(
          id: id,
          threadId: threadId,
          subject: subject,
          snippet: snippet,
          sender: sender,
          date: date,
          isRead: isRead,
          isImportant: isImportant,
          body: body,
        );

  factory EmailModel.fromGmailMessage(gmail.Message message) {
    String subject = '';
    String sender = '';
    DateTime date = DateTime.now();
    bool isRead = true;
    bool isImportant = false;

    if (message.payload != null && message.payload!.headers != null) {
      for (var header in message.payload!.headers!) {
        if (header.name == 'Subject') {
          subject = header.value ?? '';
        } else if (header.name == 'From') {
          sender = header.value ?? '';
        } else if (header.name == 'Date') {
          if (header.value != null) {
            date = _parseDate(header.value!);
          }
        }
      }
    }

    if (message.labelIds != null) {
      isRead = !message.labelIds!.contains('UNREAD');
      isImportant = message.labelIds!.contains('IMPORTANT');
    }

    String body = _extractBody(message.payload);
    if (body.isEmpty) {
      body = message.snippet ?? '';
    }

    return EmailModel(
      id: message.id ?? '',
      threadId: message.threadId ?? '',
      subject: subject,
      snippet: message.snippet ?? '',
      sender: sender,
      date: date,
      isRead: isRead,
      isImportant: isImportant,
      body: body,
    );
  }

  static String _extractBody(gmail.MessagePart? payload) {
    if (payload == null) return '';

    // Check if body data exists directly
    if (payload.body?.data != null) {
      return _decodeBase64(payload.body!.data!);
    }

    // Check for parts (multipart)
    // We prefer text/plain or text/html
    if (payload.parts != null) {
      String? htmlBody;
      String? plainBody;

      for (var part in payload.parts!) {
        if (part.mimeType == 'text/plain') {
          plainBody = _extractBody(part);
        } else if (part.mimeType == 'text/html') {
          htmlBody = _extractBody(part);
        } else if (part.parts != null) {
             // Recursive check for nested parts
             String inner = _extractBody(part);
             if (inner.isNotEmpty) return inner;
        }
      }

      // Return HTML if available, else plain
      // For this app, maybe plain is safer if we don't have WebView, but requirements say "Reader".
      // Assuming we display text for now, plain is safer.
      // But if we used WebView, HTML is better.
      // Given `EmailCard` uses `Text` widget, let's prefer plain text or strip HTML tags.
      // But to be "Reader", HTML content is key.
      // Let's return plain if available, else html (raw html in Text widget is ugly, but let's assume we want content).
      // Actually, if we return HTML, we should render it.
      // Since I didn't add `flutter_html` or `webview_flutter`, I should probably stick to `text/plain`
      // or try to strip tags from HTML.

      if (plainBody != null && plainBody.isNotEmpty) return plainBody;
      if (htmlBody != null && htmlBody.isNotEmpty) return _stripHtml(htmlBody);
    }

    return '';
  }

  static String _decodeBase64(String data) {
    try {
      // Gmail uses URL-safe Base64
      return utf8.decode(base64Url.decode(data));
    } catch (e) {
      return '';
    }
  }

  static String _stripHtml(String html) {
     // Basic strip
     return html.replaceAll(RegExp(r'<[^>]*>', multiLine: true, caseSensitive: true), '');
  }

  static DateTime _parseDate(String dateStr) {
    try {
      final cleaned = dateStr.replaceAll(RegExp(r'\(.*\)'), '').trim();
      // Try multiple formats manually or rely on HttpDateParser helper
      return HttpDateParser.parse(cleaned) ?? DateTime.now();
    } catch (e) {
      return DateTime.now();
    }
  }
}

class HttpDateParser {
  static DateTime? parse(String date) {
    try {
      // E.g. "Tue, 15 Nov 1994 08:12:31 +0200"
      // Remove extra spaces
      date = date.replaceAll(RegExp(r'\s+'), ' ');

      // Try standard HTTP date format
      // Note: intl DateFormat doesn't support 'Z' correctly for all timezone offsets in loose mode easily without exact pattern matching.
      // But let's try a few common patterns.

      final patterns = [
        "EEE, d MMM yyyy HH:mm:ss Z",
        "d MMM yyyy HH:mm:ss Z",
        "EEE, d MMM yyyy HH:mm:ss",
        "d MMM yyyy HH:mm:ss",
      ];

      for (var pattern in patterns) {
        try {
           return DateFormat(pattern, 'en_US').parse(date);
        } catch (_) {}
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
