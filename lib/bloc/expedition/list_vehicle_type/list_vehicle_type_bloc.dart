import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:vivakencanaekspedisi/data/repository/list_vehicle_type_repository.dart';
import 'package:vivakencanaekspedisi/models/vehicle_type.dart';

import '../../../data/data_providers/rest_api/expedition_rest.dart/vehicle_type_rest.dart';

part 'list_vehicle_type_event.dart';
part 'list_vehicle_type_state.dart';

class ListVehicleTypeBloc
    extends Bloc<ListVehicleTypeEvent, ListVehicleTypeState> {
  final VehicleTypeRepository vehicleTypeRepository;

  ListVehicleTypeBloc({required this.vehicleTypeRepository})
    : super(ListVehicleTypeInitial()) {
    on<ListVehicleTypeEvent>(_getListVehicleType);
  }

  Future<void> _getListVehicleType(
    ListVehicleTypeEvent event,
    Emitter<ListVehicleTypeState> emit,
  ) async {
    emit(ListVehicleTypeLoading());
    final res = await vehicleTypeRepository.getListVehicleType();
    res.fold(
      (exception) {
        emit(ListVehicleTypeLoadFailure(exception: exception));
      },
      (listVehicleType) {
        emit(ListVehicleTypeLoadSuccess(listVehicleType: listVehicleType));
      },
    );
  }
}
