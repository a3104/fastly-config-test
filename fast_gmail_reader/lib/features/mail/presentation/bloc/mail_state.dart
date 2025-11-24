part of 'mail_bloc.dart';

abstract class MailState extends Equatable {
  const MailState();
  @override
  List<Object> get props => [];
}

class MailInitial extends MailState {}
class MailLoading extends MailState {}
class MailLoaded extends MailState {
  final List<EmailMessage> emails;
  final int currentIndex;

  const MailLoaded(this.emails, {this.currentIndex = 0});

  @override
  List<Object> get props => [emails, currentIndex];
}
class MailFailure extends MailState {
  final String message;
  const MailFailure(this.message);
  @override
  List<Object> get props => [message];
}
