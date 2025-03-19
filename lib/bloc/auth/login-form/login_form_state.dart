part of 'login_form_bloc.dart';

sealed class LoginFormState extends Equatable {
  const LoginFormState();
  
  @override
  List<Object> get props => [];
}

final class LoginFormInitial extends LoginFormState {}
