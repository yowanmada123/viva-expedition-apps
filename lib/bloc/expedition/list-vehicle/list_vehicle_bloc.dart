import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../data/repository/expedition_repository.dart';
import '../../../models/vehicle.dart';

part 'list_vehicle_event.dart';
part 'list_vehicle_state.dart';

class ListVehicleBloc extends Bloc<ListVehicleEvent, ListVehicleState> {
  Timer? _timer;
  final ExpeditionRepository expeditionRepository;

  ListVehicleBloc({required this.expeditionRepository})
    : super(ListVehicleInitial()) {
    on<StartLongPollingListVehicle>(_startLongPolling);
    on<LoadListVehicle>(_loadVehicles);
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    return super.close();
  }

  void _startLongPolling(
    StartLongPollingListVehicle event,
    Emitter<ListVehicleState> emit,
  ) async {
    if (state is! ListVehicleLoading) {
      await _fetchListVehicles(emit);
    }
  }

  void _loadVehicles(
    LoadListVehicle event,
    Emitter<ListVehicleState> emit,
  ) async {
    emit(ListVehicleLoading());
    await _fetchListVehicles(emit);
  }

  Future<void> _fetchListVehicles(Emitter<ListVehicleState> emit) async {
    final res = await expeditionRepository.getVehicles();
    res.fold(
      (exception) {
        emit(ListVehicleLoadFailure());
      },
      (vehicles) {
        emit(ListVehicleInitial());
        emit(ListVehicleLoadSuccess(vehicles: vehicles));
      },
    );
  }
}
