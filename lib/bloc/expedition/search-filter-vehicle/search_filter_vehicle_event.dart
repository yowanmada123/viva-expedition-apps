part of 'search_filter_vehicle_bloc.dart';

sealed class SearchFilterVehicleEvent extends Equatable {
  const SearchFilterVehicleEvent();

  @override
  List<Object> get props => [];
}

final class SearchFilterVehicle extends SearchFilterVehicleEvent {
  final String query;
  final String status;
  final String type;
  const SearchFilterVehicle({
    this.query = "",
    this.status = "Semua",
    this.type = "Semua",
  });
}

// final class SearchVehicle extends SearchFilterVehicleEvent {
//   final String query;
//   const SearchVehicle({this.query = ""});
// }

// final class FilterVehicle extends SearchFilterVehicleEvent {
//   final String status;
//   const FilterVehicle({this.status = "All"});
// }

final class SetInitialVehicle extends SearchFilterVehicleEvent {
  final List<Vehicle> vehicles;
  const SetInitialVehicle({this.vehicles = const []});
}
