part of 'list_vehicle_type_bloc.dart';

sealed class ListVehicleTypeState extends Equatable {
  const ListVehicleTypeState();

  @override
  List<Object> get props => [];
}

final class ListVehicleTypeInitial extends ListVehicleTypeState {}

final class ListVehicleTypeLoadSuccess extends ListVehicleTypeState {
  final List<VehicleType> listVehicleType;
  const ListVehicleTypeLoadSuccess({required this.listVehicleType});
}

final class ListVehicleTypeLoadFailure extends ListVehicleTypeState {
  final Exception? exception;
  const ListVehicleTypeLoadFailure({this.exception});
}

final class ListVehicleTypeLoading extends ListVehicleTypeState {
  const ListVehicleTypeLoading();
}
