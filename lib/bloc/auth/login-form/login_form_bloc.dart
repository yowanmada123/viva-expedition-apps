import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/data_providers/rest_api/auth_rest.dart';
import '../../../models/user.dart';

part 'login_form_event.dart';
part 'login_form_state.dart';

class LoginFormBloc extends Bloc<LoginFormEvent, LoginFormState> {
  final AuthRest authRest;

  LoginFormBloc(this.authRest) : super(LoginFormInitial()) {
    // Handle LoginFormSubmitted event
    on<LoginFormSubmitted>((event, emit) async {
      emit(LoginFormLoading()); // Show loading indicator

      final result = await authRest.login(
        username: event.username,
        password: event.password,
        shif: event.shif,
      );

      result.fold(
        (error) {
          emit(LoginFormError(message: error.message!)); // Show error message
        },
        (user) {
          emit(LoginFormSuccess(user: user)); // Show success with user data
        },
      );
    });

    // Handle LoginFormLogout event
    on<LoginFormLogout>((event, emit) async {
      emit(LoginFormLoading()); // Show loading indicator

      final result = await authRest.logout();

      result.fold(
        (error) {
          emit(LoginFormError(message: error.message!)); // Show error on logout
        },
        (_) {
          emit(LoginFormInitial()); // Reset to initial state after logout
        },
      );
    });
  }
}
