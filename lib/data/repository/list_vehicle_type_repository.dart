import 'package:dartz/dartz.dart';

import '../../models/errors/custom_exception.dart';
import '../../models/expedition-user.dart';
import '../../models/vehicle.dart';
import '../../models/vehicle_type.dart';
import '../data_providers/rest_api/expedition_rest.dart/expedition_rest.dart';
import '../data_providers/rest_api/expedition_rest.dart/vehicle_type_rest.dart';

class VehicleTypeRepository {
  final VehicleTypeRest vehicleTypeRest;

  VehicleTypeRepository({required this.vehicleTypeRest});

  // Future<Either<CustomException, List<Vehicle>>> getVehicles({
  //   required String userId,
  // }) async {
  //   return vehicleTypeRest.getVehicles(userId: userId);
  // }

  // Future<Either<CustomException, void>> updateVehicleStatus({
  //   required String vehicleID,
  //   required String status,
  // }) async {
  //   return vehicleTypeRest.updateVehicleStatus(
  //     vehicleID: vehicleID,
  //     status: status,
  //   );
  // }

  Future<Either<CustomException, List<VehicleType>>>
  getListVehicleType() async {
    return vehicleTypeRest.getListVehicleType();
  }
}
