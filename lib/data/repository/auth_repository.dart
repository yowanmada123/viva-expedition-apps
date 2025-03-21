import 'package:dartz/dartz.dart';

import '../../models/auth.dart';
import '../../models/errors/custom_exception.dart';
import '../data_providers/rest_api/auth_rest.dart';
import '../data_providers/shared-preferences/shared_preferences_manager,dart';

class AuthRepository {
  final AuthRest authRest;
  final SharedPreferencesManager sharedPrefManager;

  AuthRepository({required this.authRest, required this.sharedPrefManager});

  Future<Either<CustomException, Auth>> login({
    required String username,
    required String password,
    required String shif,
  }) async {
    final res = await authRest.login(
      username: username,
      password: password,
      shif: shif,
    );
    res.fold(
      (exception) {
        return Left(exception);
      },
      (auth) {
        sharedPrefManager.write(auth.toJson());
        return right(auth);
      },
    );
  }
}
