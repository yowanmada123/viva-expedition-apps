part of 'user_expedition_bloc.dart';

sealed class UserExpeditionState extends Equatable {
  const UserExpeditionState();

  @override
  List<Object> get props => [];
}

final class UserExpeditionInitial extends UserExpeditionState {}

final class UserExpeditionLoadSuccess extends UserExpeditionState {
  final UserExpedition userExpedition;
  const UserExpeditionLoadSuccess({required this.userExpedition});
}

final class UserExpeditionLoadFailure extends UserExpeditionState {
  final Exception? exception;
  const UserExpeditionLoadFailure({this.exception});
}

final class UserExpeditionLoading extends UserExpeditionState {
  const UserExpeditionLoading();
}
