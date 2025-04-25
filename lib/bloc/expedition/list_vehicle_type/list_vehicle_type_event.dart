part of 'list_vehicle_type_bloc.dart';

sealed class ListVehicleTypeEvent extends Equatable {
  const ListVehicleTypeEvent();

  @override
  List<Object> get props => [];
}

final class LoadListVehicleType extends ListVehicleTypeEvent {
  const LoadListVehicleType();
}
