part of 'search_filter_vehicle_bloc.dart';

sealed class SearchFilterVehicleState extends Equatable {
  const SearchFilterVehicleState(
    this.vehicles,
    this.initialVehicle,
    this.selectedFilter,
    this.query,
    this.selectedType,
  );
  final List<Vehicle> vehicles;
  final List<Vehicle> initialVehicle;
  final String selectedFilter;
  final String query;
  final String selectedType;

  @override
  List<Object> get props => [
    vehicles,
    initialVehicle,
    selectedFilter,
    query,
    selectedType,
  ];
}

final class SearchFilterVehicleLoading extends SearchFilterVehicleState {
  const SearchFilterVehicleLoading({
    required vehicles,
    required initialVehicle,
    selectedFilter = "Semua",
    query = "",
    selectedType = "Semua",
  }) : super(vehicles, initialVehicle, selectedFilter, query, selectedType);
}

final class SearchFilterVehicleSuccess extends SearchFilterVehicleState {
  const SearchFilterVehicleSuccess({
    required vehicles,
    required initialVehicle,
    selectedFilter = "Semua",
    query = "",
    selectedType = "Semua",
  }) : super(vehicles, initialVehicle, selectedFilter, query, selectedType);
}
