part of 'list_vehicle_bloc.dart';

@immutable
sealed class ListVehicleEvent {}

final class LoadListVehicle extends ListVehicleEvent {}
