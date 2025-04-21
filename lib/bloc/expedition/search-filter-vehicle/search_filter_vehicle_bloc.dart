import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../models/vehicle.dart';

part 'search_filter_vehicle_event.dart';
part 'search_filter_vehicle_state.dart';

class SearchFilterVehicleBloc
    extends Bloc<SearchFilterVehicleEvent, SearchFilterVehicleState> {
  SearchFilterVehicleBloc(List<Vehicle> vehicles)
    : super(
        SearchFilterVehicleSuccess(
          vehicles: vehicles,
          initialVehicle: vehicles,
        ),
      ) {
    on<SetInitialVehicle>(setInitialVehicle);
    on<SearchFilterVehicle>(_searchFilterVehicle);
  }

  void setInitialVehicle(
    SetInitialVehicle event,
    Emitter<SearchFilterVehicleState> emit,
  ) async {
    final query = state.query;
    final selectedFilter = state.selectedFilter;
    final selectedType = state.selectedType;

    final vehicles = _searchFilter(
      query: query,
      status: selectedFilter,
      vehicles: event.vehicles,
      type: selectedType,
    );

    emit(
      SearchFilterVehicleSuccess(
        vehicles: vehicles,
        initialVehicle: event.vehicles,
        query: query,
        selectedFilter: selectedFilter,
        selectedType: selectedType,
      ),
    );
  }

  void _searchFilterVehicle(
    SearchFilterVehicle event,
    Emitter<SearchFilterVehicleState> emit,
  ) async {
    emit(
      SearchFilterVehicleLoading(
        vehicles: state.vehicles,
        initialVehicle: state.initialVehicle,
        selectedFilter: event.status,
        query: event.query,
        selectedType: event.type,
      ),
    );

    final query = event.query.toLowerCase().trim();
    final status = event.status;
    final type = event.type;

    final result = _searchFilter(
      query: query,
      status: status,
      vehicles: state.initialVehicle,
      type: type,
    );
    emit(
      SearchFilterVehicleSuccess(
        vehicles: result,
        initialVehicle: state.initialVehicle,
        selectedFilter: event.status,
        query: event.query,
        selectedType: event.type,
      ),
    );
  }

  List<Vehicle> _searchFilter({
    required String query,
    required String type,
    required String status,
    required List<Vehicle> vehicles,
  }) {
    late List<Vehicle> result;
    late List<Vehicle> resultName;
    if (query.isEmpty) {
      result =
          vehicles.where((vehicle) {
            return ((status == 'Semua' ||
                    (status == 'Tersedia' && vehicle.isIdle) ||
                    (status == 'Siap' && vehicle.isReady) ||
                    (status == 'Kirim' && vehicle.isDelivery) ||
                    (status == 'Muat' && vehicle.isLoading) ||
                    (status == 'Blokir' && vehicle.isBanned)) &&
                (type == 'Semua' || vehicle.vehicleType == type));
          }).toList();

      return result;
    } else {
      resultName =
          vehicles.where((vehicle) {
            return vehicle.driverName.toLowerCase().contains(query) ||
                vehicle.vehicleID.toLowerCase().contains(query) ||
                vehicle.expDescr.toLowerCase().contains(query);
          }).toList();

      result =
          resultName.where((vehicle) {
            return ((status == 'Semua' ||
                    (status == 'Tersedia' && vehicle.isIdle) ||
                    (status == 'Siap' && vehicle.isReady) ||
                    (status == 'Kirim' && vehicle.isDelivery) ||
                    (status == 'Muat' && vehicle.isLoading) ||
                    (status == 'Blokir' && vehicle.isBanned)) &&
                (type == 'Semua' || vehicle.vehicleType == type));
          }).toList();
    }

    return result;
  }
}
