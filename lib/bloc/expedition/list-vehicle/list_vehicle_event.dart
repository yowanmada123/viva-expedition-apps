part of 'list_vehicle_bloc.dart';

sealed class ListVehicleEvent {}

final class StartLongPollingListVehicle extends ListVehicleEvent {}

final class LoadListVehicle extends ListVehicleEvent {}
