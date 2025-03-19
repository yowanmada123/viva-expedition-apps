import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../models/user.dart';

part 'authentication_event.dart';
part 'authentication_state.dart';

class AuthenticationBloc
    extends Bloc<AuthenticationEvent, AuthenticationState> {
  AuthenticationBloc() : super(NotAuthenticated()) {
    on<SetAuthenticationStatus>(_setAuthenticationStatus);
  }

  void _setAuthenticationStatus(
    SetAuthenticationStatus event,
    Emitter<AuthenticationState> emit,
  ) {
    if (event.isAuthenticated && event.user != null) {
      emit(Authenticated(user: event.user!));
    } else {
      emit(NotAuthenticated());
    }
  }
}
