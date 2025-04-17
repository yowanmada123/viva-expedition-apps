part of 'login_form_bloc.dart';

sealed class LoginFormEvent extends Equatable {
  const LoginFormEvent();

  @override
  List<Object> get props => [];
}

final class LoginFormSubmitted extends LoginFormEvent {
  final String username;
  final String password;

  const LoginFormSubmitted({required this.username, required this.password});

  @override
  List<Object> get props => [username, password];
}

final class LoginFormLogout extends LoginFormEvent {}
