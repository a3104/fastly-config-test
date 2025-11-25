part of 'mail_bloc.dart';

abstract class MailEvent extends Equatable {
  const MailEvent();
  @override
  List<Object> get props => [];
}

class MailFetchRequested extends MailEvent {
  final bool isRefresh;
  const MailFetchRequested({this.isRefresh = false});
}

class MailSwipedRight extends MailEvent {
  final EmailMessage email;
  const MailSwipedRight(this.email);
}

class MailSwipedLeft extends MailEvent {
  final EmailMessage email;
  const MailSwipedLeft(this.email);
}

class MailUndoRequested extends MailEvent {}
