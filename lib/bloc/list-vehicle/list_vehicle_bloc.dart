import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'list_vehicle_event.dart';
part 'list_vehicle_state.dart';

class ListVehicleBloc extends Bloc<ListVehicleEvent, ListVehicleState> {
  ListVehicleBloc() : super(ListVehicleInitial()) {
    on<ListVehicleEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
