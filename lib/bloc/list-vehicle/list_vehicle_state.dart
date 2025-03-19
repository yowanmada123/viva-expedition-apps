part of 'list_vehicle_bloc.dart';

@immutable
sealed class ListVehicleState {}

final class ListVehicleInitial extends ListVehicleState {}

final class ListVehicleLoadSuccess extends ListVehicleState {
  final List<Vehicle> vehicles;

  ListVehicleLoadSuccess({required this.vehicles});
}

final class ListVehicleLoadFailure extends ListVehicleState {}

final class ListVehicleLoading extends ListVehicleState {}
