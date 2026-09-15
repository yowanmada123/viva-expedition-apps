import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../models/errors/custom_exception.dart';
import '../../../../models/expedition-user.dart';
import '../../../../models/vehicle.dart';
import '../../../../utils/net_utils.dart';

class ExpeditionRest {
  Dio http;

  ExpeditionRest(this.http);

  Future<Either<CustomException, List<Vehicle>>> getVehicles({
    required String userId,
  }) async {
    try {
      http.options.headers['requiresToken'] = true;
      final body = {'user_id': userId};

      log('Request to ${http.options.baseUrl}/api/viva/exp_vhc/getExpVehicle');
      final response = await http.post(
        "api/viva/exp_vhc/getExpVehicle",
        data: body,
      );
      // log('Response body: ${response.data}');
      if (response.statusCode == 200) {
        // log('Response body: ${response.data}');
        final body = response.data;
        final vehicles = List<Vehicle>.from(
          body['data'].map((e) {
            return Vehicle.fromMap(e);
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

  Future<Either<CustomException, UserExpedition>> getUserExpedition() async {
    try {
      http.options.headers['requiresToken'] = true;
      final body = {};
      log('Request to ${http.options.baseUrl}/api/viva/exp_vhc/getUserExp');
      final response = await http.post(
        "api/viva/exp_vhc/getUserExp",
        data: body,
      );
      log('Response body: ${response.data}');
      if (response.statusCode == 200) {
        // log('Response body: ${response.data}');
        final body = response.data;
        final userExpedition = UserExpedition.fromMap(body['data'][0]);
        return Right(userExpedition);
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

  Future<Either<CustomException, void>> updateVehicleStatus({
    required String vehicleID,
    required String status,
  }) async {
    try {
      final body = {
        'vehicle_id': vehicleID,
        'to_avail': status,
        'to_stat': 'Y',
      };
      log(
        'Request to ${http.options.baseUrl}/api/viva/exp_vhc/deleteActivateExpVhc',
      );
      final response = await http.post(
        "api/viva/exp_vhc/deleteActivateExpVhc",
        data: body,
      );
      if (response.statusCode == 200) {
        // log('Response body: ${response.data}');
        return const Right(null);
      } else {
        return Left(NetUtils.parseErrorResponse(response: response.data));
      }
    } on Exception catch (e) {
      return Future.value(Left(CustomException(message: e.toString())));
    } catch (e) {
      return Left(CustomException(message: e.toString()));
    }
  }
}
