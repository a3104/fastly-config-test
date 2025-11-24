import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/email_message.dart';
import '../../domain/usecases/get_emails_usecase.dart';
import '../../domain/usecases/mark_as_read_usecase.dart';
import '../../domain/usecases/mark_as_important_usecase.dart';
import '../../domain/usecases/undo_action_usecase.dart';

part 'mail_event.dart';
part 'mail_state.dart';

class MailBloc extends Bloc<MailEvent, MailState> {
  final GetEmailsUseCase getEmailsUseCase;
  final MarkAsReadUseCase markAsReadUseCase;
  final MarkAsImportantUseCase markAsImportantUseCase;
  final UndoActionUseCase undoActionUseCase;

  List<EmailMessage> _emails = [];
  String? _nextPageToken;
  final List<UndoParams> _undoHistory = [];

  // Track the current reading index to trigger pre-fetch
  int _currentIndex = 0;

  MailBloc({
    required this.getEmailsUseCase,
    required this.markAsReadUseCase,
    required this.markAsImportantUseCase,
    required this.undoActionUseCase,
  }) : super(MailInitial()) {
    on<MailFetchRequested>(_onMailFetchRequested);
    on<MailSwipedRight>(_onMailSwipedRight);
    on<MailSwipedLeft>(_onMailSwipedLeft);
    on<MailUndoRequested>(_onMailUndoRequested);
  }

  Future<void> _onMailFetchRequested(MailFetchRequested event, Emitter<MailState> emit) async {
    if (state is MailInitial) {
      emit(MailLoading());
    }

    if (event.isRefresh) {
      _emails = [];
      _nextPageToken = null;
      _undoHistory.clear();
      _currentIndex = 0;
      emit(MailLoading()); // Force reload UI
    }

    final result = await getEmailsUseCase(_nextPageToken);
    result.fold(
      (failure) => emit(MailFailure(failure.message)),
      (emails) {
        // Append new emails
        final ids = _emails.map((e) => e.id).toSet();
        final newEmails = emails.where((e) => !ids.contains(e.id)).toList();
        _emails.addAll(newEmails);

        // IMPORTANT: We must update the state with the NEW list but maintain index.
        emit(MailLoaded(List.from(_emails), currentIndex: _currentIndex));
      },
    );
  }

  Future<void> _onMailSwipedRight(MailSwipedRight event, Emitter<MailState> emit) async {
    final email = event.email;
    _currentIndex++;

    _undoHistory.add(UndoParams(email.id, UndoType.markAsRead));

    markAsReadUseCase(email.id);

    // Prefetch if needed
    if (_emails.length - _currentIndex < 5) {
      add(const MailFetchRequested());
    }

    // We emit state to update currentIndex, but usually UI handles the visual transition.
    // However, for consistency:
    emit(MailLoaded(List.from(_emails), currentIndex: _currentIndex));
  }

  Future<void> _onMailSwipedLeft(MailSwipedLeft event, Emitter<MailState> emit) async {
    final email = event.email;
    _currentIndex++;

    _undoHistory.add(UndoParams(email.id, UndoType.markAsImportant));

    markAsImportantUseCase(email.id);

    if (_emails.length - _currentIndex < 5) {
      add(const MailFetchRequested());
    }

    emit(MailLoaded(List.from(_emails), currentIndex: _currentIndex));
  }

  Future<void> _onMailUndoRequested(MailUndoRequested event, Emitter<MailState> emit) async {
    if (_undoHistory.isEmpty) return;

    final lastAction = _undoHistory.removeLast();
    _currentIndex--;
    if (_currentIndex < 0) _currentIndex = 0;

    await undoActionUseCase(lastAction);

    emit(MailLoaded(List.from(_emails), currentIndex: _currentIndex));
  }
}
