part of 'search_filter_vehicle_bloc.dart';

sealed class SearchFilterVehicleState extends Equatable {
  const SearchFilterVehicleState(
    this.vehicles,
    this.initialVehicle,
    this.selectedFilter,
    this.query,
  );
  final List<Vehicle> vehicles;
  final List<Vehicle> initialVehicle;
  final String selectedFilter;
  final String query;

  @override
  List<Object> get props => [vehicles, initialVehicle, selectedFilter, query];
}

final class SearchFilterVehicleLoading extends SearchFilterVehicleState {
  const SearchFilterVehicleLoading({
    required vehicles,
    required initialVehicle,
    selectedFilter = "Semua",
    query = "",
  }) : super(vehicles, initialVehicle, selectedFilter, query);
}

final class SearchFilterVehicleSuccess extends SearchFilterVehicleState {
  const SearchFilterVehicleSuccess({
    required vehicles,
    required initialVehicle,
    selectedFilter = "Semua",
    query = "",
  }) : super(vehicles, initialVehicle, selectedFilter, query);
}
