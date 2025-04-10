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
    if (state.vehicles.isEmpty) {
      emit(
        SearchFilterVehicleSuccess(
          vehicles: event.vehicles,
          initialVehicle: event.vehicles,
        ),
      );
    }
  }

  // void _searchVehicle(
  //   SearchVehicle event,
  //   Emitter<SearchFilterVehicleState> emit,
  // ) async {
  //   emit(
  //     SearchFilterVehicleLoading(
  //       vehicles: state.vehicles,
  //       initialVehicle: state.initialVehicle,
  //       selectedFilter: state.selectedFilter,
  //       query: event.query,
  //     ),
  //   );

  //   final query = event.query.toLowerCase();

  //   if (query.isEmpty) {
  //     emit(
  //       SearchFilterVehicleSuccess(
  //         vehicles: state.initialVehicle,
  //         initialVehicle: state.initialVehicle,
  //         selectedFilter: state.selectedFilter,
  //       ),
  //     );
  //   }
  //   final result =
  //       state.initialVehicle.where((vehicle) {
  //         return vehicle.driverName.toLowerCase().contains(query) ||
  //             vehicle.vehicleID.toLowerCase().contains(query) ||
  //             vehicle.expDescr.toLowerCase().contains(query);
  //       }).toList();

  //   emit(
  //     SearchFilterVehicleSuccess(
  //       vehicles: result,
  //       initialVehicle: state.initialVehicle,
  //       selectedFilter: state.selectedFilter,
  //       query: event.query,
  //     ),
  //   );
  // }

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

    final query = event.query.toLowerCase();
    final status = event.status;

    if (query.isEmpty) {
      final result =
          state.initialVehicle.where((vehicle) {
            return (status == 'All' ||
                (status == 'Idle' && vehicle.isIdle) ||
                (status == 'Ready' && vehicle.isReady) ||
                (status == 'Delivery' && vehicle.isDelivery) ||
                (status == 'Loading' && vehicle.isLoading) ||
                (status == 'Banned' && vehicle.isBanned));
          }).toList();

      emit(
        SearchFilterVehicleSuccess(
          vehicles: result,
          initialVehicle: state.initialVehicle,
          selectedFilter: event.status,
          query: event.query,
        ),
      );
    } else {
      final result =
          state.initialVehicle.where((vehicle) {
            return vehicle.driverName.toLowerCase().contains(query) ||
                vehicle.vehicleID.toLowerCase().contains(query) ||
                vehicle.expDescr.toLowerCase().contains(query);
          }).toList();

      emit(
        SearchFilterVehicleSuccess(
          vehicles: result,
          initialVehicle: state.initialVehicle,
          selectedFilter: event.status,
          query: event.query,
        ),
      );
    }
  }
}
