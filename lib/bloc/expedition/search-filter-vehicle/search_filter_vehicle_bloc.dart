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
    // on<SearchVehicle>(_searchVehicle);
    on<SearchFilterVehicle>(_searchFilterVehicle);
  }

  void setInitialVehicle(
    SetInitialVehicle event,
    Emitter<SearchFilterVehicleState> emit,
  ) async {
    final query = state.query;
    final selectedFilter = state.selectedFilter;

    final vehicles = _searchFilter(
      query: query,
      status: selectedFilter,
      vehicles: event.vehicles,
    );

    emit(
      SearchFilterVehicleSuccess(
        vehicles: vehicles,
        initialVehicle: event.vehicles,
        query: query,
        selectedFilter: selectedFilter,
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
      ),
    );

    final query = event.query.toLowerCase().trim();
    final status = event.status;

    final result = _searchFilter(
      query: query,
      status: status,
      vehicles: state.initialVehicle,
    );
    emit(
      SearchFilterVehicleSuccess(
        vehicles: result,
        initialVehicle: state.initialVehicle,
        selectedFilter: event.status,
        query: event.query,
      ),
    );
  }

  List<Vehicle> _searchFilter({
    required String query,
    required String status,
    required List<Vehicle> vehicles,
  }) {
    late List<Vehicle> result;
    if (query.isEmpty) {
      result =
          vehicles.where((vehicle) {
            return (status == 'Semua' ||
                (status == 'Tersedia' && vehicle.isIdle) ||
                (status == 'Siap' && vehicle.isReady) ||
                (status == 'Kirim' && vehicle.isDelivery) ||
                (status == 'Muat' && vehicle.isLoading) ||
                (status == 'Blokir' && vehicle.isBanned));
          }).toList();

      return result;
    } else {
      result =
          vehicles.where((vehicle) {
            return vehicle.driverName.toLowerCase().contains(query) ||
                vehicle.vehicleID.toLowerCase().contains(query) ||
                vehicle.expDescr.toLowerCase().contains(query);
          }).toList();
    }

    return result;
  }
}
