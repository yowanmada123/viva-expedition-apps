import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../models/errors/custom_exception.dart';
import '../../../../models/vehicle_type.dart';
import '../../../../utils/net_utils.dart';

class VehicleTypeRest {
  Dio http;

  VehicleTypeRest(this.http);

  Future<Either<CustomException, List<VehicleType>>>
  getListVehicleType() async {
    try {
      http.options.headers['requiresToken'] = true;
      final body = {'key_id': "VH_TYPE"};
      log(
        'Request to https://v2.kencana.org/api/viva/exp_vhc/getApplConstant (POST)',
      );
      log('Request body getApplConstant: $body');
      final response = await http.post(
        "api/viva/exp_vhc/getApplConstant",
        data: body,
      );
      if (response.statusCode == 200) {
        // log('Response body: ${response.data}');
        final body = response.data;
        final vehicles = List<VehicleType>.from(
          body['data'].map((e) {
            return VehicleType.fromMap(e);
          }),
        );
        return Right(vehicles);
      } else {
        return Left(NetUtils.parseErrorResponse(response: response.data));
      }
    } on DioException catch (e) {
      return Left(NetUtils.parseDioException(e));
    } on Exception catch (e) {
      if (e is DioException) {
        return Left(NetUtils.parseDioException(e));
      }
      return Future.value(Left(CustomException(message: e.toString())));
    } catch (e) {
      return Left(CustomException(message: e.toString()));
    }
  }

  // Future<Either<CustomException, UserExpedition>> getUserExpedition() async {
  //   try {
  //     http.options.headers['requiresToken'] = true;
  //     final body = {};
  //     log(
  //       'Request to https://v2.kencana.org/api/viva/exp_vhc/getUserExp (POST)',
  //     );
  //     final response = await http.post(
  //       "api/viva/exp_vhc/getUserExp",
  //       data: body,
  //     );
  //     if (response.statusCode == 200) {
  //       // log('Response body: ${response.data}');
  //       final body = response.data;
  //       final userExpedition = UserExpedition.fromMap(body['data'][0]);
  //       return Right(userExpedition);
  //     } else {
  //       return Left(NetUtils.parseErrorResponse(response: response.data));
  //     }
  //   } on Exception catch (e) {
  //     if (e is DioException) {
  //       return Left(NetUtils.parseDioException(e));
  //     }
  //     return Future.value(Left(CustomException(message: e.toString())));
  //   } catch (e) {
  //     return Left(CustomException(message: e.toString()));
  //   }
  // }

  // Future<Either<CustomException, void>> updateVehicleStatus({
  //   required String vehicleID,
  //   required String status,
  // }) async {
  //   try {
  //     final body = {
  //       'vehicle_id': vehicleID,
  //       'to_avail': status,
  //       'to_stat': 'Y',
  //     };
  //     log(
  //       'Request to https://v2.kencana.org/api/viva/exp_vhc/deleteActivateExpVhc (POST)',
  //     );
  //     final response = await http.post(
  //       "api/viva/exp_vhc/deleteActivateExpVhc",
  //       data: body,
  //     );
  //     if (response.statusCode == 200) {
  //       // log('Response body: ${response.data}');
  //       return const Right(null);
  //     } else {
  //       return Left(NetUtils.parseErrorResponse(response: response.data));
  //     }
  //   } on Exception catch (e) {
  //     return Future.value(Left(CustomException(message: e.toString())));
  //   } catch (e) {
  //     return Left(CustomException(message: e.toString()));
  //   }
  // }
}
