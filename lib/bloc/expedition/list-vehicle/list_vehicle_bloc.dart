import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

import '../../../data/repository/expedition_repository.dart';
import '../../../models/vehicle.dart';

part 'list_vehicle_event.dart';
part 'list_vehicle_state.dart';

class ListVehicleBloc extends Bloc<ListVehicleEvent, ListVehicleState> {
  final ExpeditionRepository expeditionRepository;

  ListVehicleBloc({
    required this.expeditionRepository,
  }) : super(ListVehicleInitial()) {
    on<LoadListVehicle>(_loadVehicles);
  }

  void _loadVehicles(
    LoadListVehicle event,
    Emitter<ListVehicleState> emit,
  ) async {
    emit(ListVehicleLoading());
    final res = await expeditionRepository.getVehicles();
    res.fold(
      (exception) => emit(ListVehicleLoadFailure()),
      (vehicles) => emit(ListVehicleLoadSuccess(vehicles: vehicles)),
    );
  }
}
