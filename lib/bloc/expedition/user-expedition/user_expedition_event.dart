part of 'user_expedition_bloc.dart';

sealed class UserExpeditionEvent extends Equatable {
  const UserExpeditionEvent();

  @override
  List<Object> get props => [];
}

final class LoadUserExpedition extends UserExpeditionEvent {
  const LoadUserExpedition();
}
