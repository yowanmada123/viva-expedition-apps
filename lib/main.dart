import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'bloc/auth/authentication/authentication_bloc.dart';
import 'data/data_providers/rest_api/auth_rest.dart';
import 'data/data_providers/rest_api/expedition_rest.dart/expedition_rest.dart';
import 'data/data_providers/rest_api/expedition_rest.dart/vehicle_type_rest.dart';
import 'data/data_providers/shared-preferences/shared_preferences_key.dart';
import 'data/data_providers/shared-preferences/shared_preferences_manager.dart';
import 'data/repository/auth_repository.dart';
import 'data/repository/expedition_repository.dart';
import 'data/repository/list_vehicle_type_repository.dart';
import 'environment.dart';
import 'presentation/admin_ekspedisi/admin_ekspedisi_dashboard_screen.dart';
import 'presentation/driver/driver_dashboard_screen.dart';
import 'presentation/login/login_form_screen.dart';
import 'utils/interceptors/dio_request_token_interceptor.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // init Hydrated Storage
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory:
        kIsWeb
            ? HydratedStorageDirectory.web
            : HydratedStorageDirectory((await getTemporaryDirectory()).path),
  );

  // init shared preferences
  final authSharedPref = SharedPreferencesManager(
    key: SharedPreferencesKey.authKey,
  );

  // init dio http client
  final dioClient = Dio(Environment.dioBaseOptions)
    ..interceptors.addAll([DioRequestTokenInterceptor()]);

  // init data provider layer
  final authRest = AuthRest(dioClient);
  final expeditionRest = ExpeditionRest(dioClient);
  final vehicleTypeRest = VehicleTypeRest(dioClient);

  // init repository layer
  final authRepository = AuthRepository(
    authRest: authRest,
    authSharedPref: authSharedPref,
  );
  final expeditionRepository = ExpeditionRepository(
    expeditionRest: expeditionRest,
  );

  final vehicleTypeRepository = VehicleTypeRepository(
    vehicleTypeRest: vehicleTypeRest,
  );

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: authRepository),
        RepositoryProvider.value(value: expeditionRepository),
        RepositoryProvider.value(value: vehicleTypeRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(lazy: false, create: (context) => AuthenticationBloc()),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      builder:
          (context, widget) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Viva Kencana Ekspedisi',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
              primaryColor: Color(0xff1E4694),
              hintColor: Color(0xffF1F1F1),
              fontFamily: "Poppins",
              textTheme: TextTheme(
                displayLarge: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: "FE-Font",
                ),
                titleLarge: const TextStyle(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  fontFamily: "FE-Font",
                ),
                bodyMedium: const TextStyle(fontFamily: "FE-Font"),
                displaySmall: const TextStyle(
                  fontFamily: "FE-Font",
                  fontSize: 12,
                ),
                labelSmall: const TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 12,
                ),
                labelMedium: const TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 14,
                ),
                labelLarge: const TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                headlineLarge: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ),

            home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
              builder: (context, state) {
                if (state is Authenticated) {
                  // TODO: check yang login apakah admin atau driver
                  final user = state.user;
                  // USAGE: if (user.isAdmin) or if (user.isDriver)
                  if (true) {
                    return AdminEkspedisiDashboardScreen();
                  } else if (true) {
                    return DriverDashboardScreen();
                  } else {
                    return Container();
                  }
                } else {
                  return LoginFormScreen();
                }
              },
            ),
          ),
    );
  }
}
