import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import 'bloc/auth/authentication/authentication_bloc.dart';
import 'data/data_providers/rest_api/auth_rest.dart';
import 'data/data_providers/rest_api/expedition_rest.dart/expedition_rest.dart';
import 'data/repository/expedition_repository.dart';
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

  // init any http client
  final httpClient = Client();

  // init dio http client
  final dio = Dio(Environment.dioBaseOptions)
    ..interceptors.addAll([DioRequestTokenInterceptor()]);

  // init data provider layer
  final authRest = AuthRest(httpClient);
  final expeditionRest = ExpeditionRest(httpClient);

  // init repository layer
  final expeditionRepository = ExpeditionRepository(expeditionRest);

  runApp(
    MultiRepositoryProvider(
      providers: [RepositoryProvider.value(value: expeditionRepository)],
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

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VIVA Super Apps',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: (context, state) {
          if (state is Authenticated) {
            //TODO: check yang login apakah admin atau driver
            final user = state.user;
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
    );
  }
}
