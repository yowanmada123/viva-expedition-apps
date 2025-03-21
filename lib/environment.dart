import 'package:dio/dio.dart';

class Environment {
  static const apiPath = 'https://v2.kencana.org/';
  static BaseOptions dioBaseOptions = BaseOptions(
    baseUrl: apiPath,
    connectTimeout: Duration(milliseconds: 5000),
    receiveTimeout: Duration(milliseconds: 3000),
    contentType: 'application/json',
  );
}
