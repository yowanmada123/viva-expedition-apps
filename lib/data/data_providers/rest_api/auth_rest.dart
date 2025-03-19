import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http/http.dart';

import '../../../models/errors/custom_exception.dart';
import '../../../models/user.dart';
import '../../../utils/net_utils.dart';

class AuthRest {
  final Client http;

  AuthRest(this.http);

  Future<Either<CustomException, User>> login({
    required String username,
    required String password,
    required String shif,
  }) async {
    try {
      final body = {
        'username': username,
        'password': password,
        'shif': shif,
      };
      log('Request to https://v2.kencana.org/api/login (POST)');
      final response = await http.post(
        Uri.https("https://v2.kencana.org/", "api/login"),
        body: body,
      );
      if (response.statusCode == 200) {
        log('Response body: ${response.body}');
        final body = json.decode(response.body);
        final user = User.fromMap(body);
        return Right(user);
      } else {
        return Left(NetUtils.parseErrorResponse(response: response));
      }
    } on Exception catch (e) {
      return Future.value(Left(CustomException(message: e.toString())));
    } catch (e) {
      return Left(CustomException(message: e.toString()));
    }
  }

  Future<Either<CustomException, void>> logout() async {
    try {
      log('Request to https://v2.kencana.org/api/logout (GET))');
      final response = await http.get(
        Uri.https("https://v2.kencana.org/", "api/login"),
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
