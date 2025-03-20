import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart';

import '../../../../models/errors/custom_exception.dart';
import '../../../../models/vehicle.dart';
import '../../../../utils/net_utils.dart';

class ExpeditionRest {
  final Client http;

  ExpeditionRest(this.http);

  Future<Either<CustomException, List<Vehicle>>> getVehicles() async {
    try {
      log('Request to https://v2.kencana.org/api/viva/exp_vhc/getExpVhclogin (POST)');
      final response = await http.post(
        Uri.https("https://v2.kencana.org/", "api/viva/exp_vhc/getExpVhclogin"),
      );
      if (response.statusCode == 200) {
        log('Response body: ${response.body}');
        final body = json.decode(response.body);
        final vehicles = List<Vehicle>.from(body['data'].map((e) {
          return Vehicle.fromMap(e);
        }));
        return Right(vehicles);
      } else {
        return Left(NetUtils.parseErrorResponse(response: response));
      }
    } on Exception catch (e) {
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
        'to_stat': 'Y'
      };
      log('Request to https://v2.kencana.org/api/viva/exp_vhc/deleteActivateExpVhc (POST)');
      final response = await http.post(
        Uri.https(
            "https://v2.kencana.org/", "api/viva/exp_vhc/deleteActivateExpVhc"),
        body: body,
      );
      if (response.statusCode == 200) {
        log('Response body: ${response.body}');
        return const Right(null);
      } else {
        return Left(NetUtils.parseErrorResponse(response: response));
      }
    } on Exception catch (e) {
      return Future.value(Left(CustomException(message: e.toString())));
    } catch (e) {
      return Left(CustomException(message: e.toString()));
    }
  }
}
