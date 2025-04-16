import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../data/repository/expedition_repository.dart';
import '../../../models/expedition-user.dart';

part 'user_expedition_event.dart';
part 'user_expedition_state.dart';

class UserExpeditionBloc
    extends Bloc<UserExpeditionEvent, UserExpeditionState> {
  final ExpeditionRepository expeditionRepository;

  UserExpeditionBloc({required this.expeditionRepository})
    : super(UserExpeditionInitial()) {
    on<UserExpeditionEvent>(_getUserExpedition);
  }

  Future<void> _getUserExpedition(
    UserExpeditionEvent event,
    Emitter<UserExpeditionState> emit,
  ) async {
    emit(UserExpeditionLoading());
    final res = await expeditionRepository.getUserExpedition();
    res.fold(
      (exception) {
        emit(UserExpeditionLoadFailure(exception: exception));
      },
      (userExpedition) {
        emit(UserExpeditionLoadSuccess(userExpedition: userExpedition));
      },
    );
  }
}
