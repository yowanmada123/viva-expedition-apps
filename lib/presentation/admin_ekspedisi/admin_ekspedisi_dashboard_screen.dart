import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:vivasuperapps/models/vehicle.dart';

import '../../bloc/auth/logout/logout_bloc.dart';
import '../../bloc/expedition/list-vehicle/list_vehicle_bloc.dart';
import '../../bloc/expedition/update-vehicle-status/update_vehicle_status_bloc.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/expedition_repository.dart';

class AdminEkspedisiDashboardScreen extends StatelessWidget {
  const AdminEkspedisiDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expeditionRepository = context.read<ExpeditionRepository>();
    final authRepository = context.read<AuthRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (context) =>
                  ListVehicleBloc(expeditionRepository: expeditionRepository),
        ),
        BlocProvider(create: (context) => LogoutBloc(authRepository)),
      ],
      child: const AdminEkspedisiDashboardView(),
    );
  }
}

class AdminEkspedisiDashboardView extends StatefulWidget {
  const AdminEkspedisiDashboardView({super.key});

  @override
  State<AdminEkspedisiDashboardView> createState() =>
      _AdminEkspedisiDashboardViewState();
}

class _AdminEkspedisiDashboardViewState
    extends State<AdminEkspedisiDashboardView> {
  Timer? _timer;

  @override
  void initState() {
    context.read<ListVehicleBloc>().add(LoadListVehicle());
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 5), (timer) async {
      context.read<ListVehicleBloc>().add(StartLongPollingListVehicle());
    });
    //

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Ekspedisi',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: BlocConsumer<LogoutBloc, LogoutState>(
              listener: (context, state) {
                if (state is LogoutFailure) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Logout Not Success")));
                } else if (state is LogoutSuccess) {
                  // BlocProvider.of<AuthenticationBloc>(context).add(
                  //   SetAuthenticationStatus(
                  //     isAuthenticated: true,
                  //     user: state.user,
                  //   ),
                  // );
                }
              },
              builder: (context, state) {
                return GestureDetector(
                  onTap: () {
                    if (state is! LogoutLoading) {
                      context.read<LogoutBloc>().add(LogoutPressed());
                    }
                  },
                  child: Icon(Icons.logout, color: Colors.white),
                );
              },
            ),
          ),
        ],
        backgroundColor: Theme.of(context).primaryColor,
      ),
      backgroundColor: Theme.of(context).hintColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          padding: EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withValues(alpha: 0.3),
                                blurRadius: 5,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  BuildSection(
                                    title: 'Left Section',
                                    color: Colors.blue,
                                  ),
                                  BuildSection(
                                    title: 'Center Section',
                                    color: Colors.green,
                                  ),
                                  BuildSection(
                                    title: 'Right Section',
                                    color: Colors.red,
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  BuildSection(
                                    title: 'Left Section',
                                    color: Colors.orange,
                                  ),
                                  BuildSection(
                                    title: 'Center Section',
                                    color: Colors.purple,
                                  ),
                                  BuildSection(
                                    title: 'Right Section',
                                    color: Colors.yellow,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 8.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withValues(alpha: 0.2),
                                    blurRadius: 5,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              height: 40,
                              child: TextField(
                                style: Theme.of(context).textTheme.labelSmall,
                                decoration: InputDecoration(
                                  labelText: 'Search',
                                  labelStyle:
                                      Theme.of(context).textTheme.labelSmall,
                                  hintStyle:
                                      Theme.of(context).textTheme.labelSmall,
                                  prefixStyle:
                                      Theme.of(context).textTheme.labelSmall,
                                  suffixStyle:
                                      Theme.of(context).textTheme.labelSmall,
                                  prefixIcon: Icon(Icons.search),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                padding: EdgeInsets.symmetric(horizontal: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Icon(Icons.sort, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.0),
                      Text(
                        "List Kendaraan",
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                ),
              ]),
            ),

            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              sliver: SliverToBoxAdapter(
                child: BlocBuilder<ListVehicleBloc, ListVehicleState>(
                  builder: (context, state) {
                    if (state is ListVehicleLoading) {
                      return Center(child: CircularProgressIndicator());
                    } else if (state is ListVehicleLoadSuccess) {
                      return GridView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10.0,
                          mainAxisSpacing: 10.0,
                          childAspectRatio: 0.80,
                        ),
                        itemCount: state.vehicles.length,
                        itemBuilder: (context, index) {
                          return BuildGridItem(vehicle: state.vehicles[index]);
                        },
                      );
                    } else if (state is ListVehicleLoadFailure) {
                      return Text("error");
                    }
                    return Container();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String getImagePath(Vehicle vehicle) {
  if (!vehicle.isBanned) {
    if (vehicle.isDelivery) {
      return 'assets/svg/otw.svg';
    } else if (vehicle.isIdle) {
      return 'assets/svg/iddle.svg';
    } else if (vehicle.isLoading) {
      return 'assets/svg/load.svg';
    } else if (vehicle.isReady) {
      return 'assets/svg/ready.svg';
    } else {
      return 'assets/svg/na.svg';
    }
  } else {
    return 'assets/svg/ban.svg';
  }
}

String getStatusVehicle(Vehicle vehicle) {
  if (!vehicle.isBanned) {
    if (vehicle.isDelivery) {
      return 'Kirim';
    } else if (vehicle.isIdle) {
      return 'Tersedia';
    } else if (vehicle.isLoading) {
      return 'Muat';
    } else if (vehicle.isReady) {
      return 'Ready';
    } else {
      return "-";
    }
  } else {
    return 'Blokir';
  }
}

Color getStatusColor(Vehicle vehicle) {
  if (!vehicle.isBanned) {
    if (vehicle.isDelivery) {
      return Color(0xff1700E5);
    } else if (vehicle.isIdle) {
      return Color(0xffD9D9D9);
    } else if (vehicle.isLoading) {
      return Color(0xffFFD301);
    } else if (vehicle.isReady) {
      return Color(0xff66ED12);
    } else {
      return Color.fromARGB(255, 88, 88, 88);
    }
  } else {
    return Color(0xffFF0000);
  }
}

class BuildSection extends StatelessWidget {
  final String title;
  final Color color;

  const BuildSection({super.key, required this.title, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
        SizedBox(width: 5),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Title',
              style: TextStyle(
                fontFamily: "FE-Font",
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 5),
            Text("120", style: Theme.of(context).textTheme.displaySmall),
          ],
        ),
      ],
    );
  }
}

class BuildGridItem extends StatelessWidget {
  final Vehicle vehicle;

  const BuildGridItem({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (!vehicle.isBanned) {
          final listVehicleBloc = context.read<ListVehicleBloc>();
          final reload = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              final ExpeditionRepository expeditionRepository = context.read();
              return MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create:
                        (context) => UpdateVehicleStatusBloc(
                          expeditionRepository: expeditionRepository,
                        ),
                  ),
                  BlocProvider.value(value: listVehicleBloc),
                ],
                child: ConfirmationDialog(vehicle: vehicle),
              );
            },
          );

          if (reload != null) {
            if (reload) {
              context.read<ListVehicleBloc>().add(LoadListVehicle());
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Update Success")));
            } else {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Update Gagal")));
            }
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.3),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 10,
              right: 10,
              child: Row(
                children: [
                  Text(
                    getStatusVehicle(vehicle),
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  SizedBox(width: 5),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: getStatusColor(vehicle),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),
            Center(
              child: SvgPicture.asset(
                getImagePath(vehicle),
                width: 80,
                height: 70,
              ),
            ),
            Positioned(
              bottom: 15,
              left: 10,
              right: 10,
              child: Column(
                children: [
                  Text(
                    vehicle.vehicleID,
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                  SizedBox(height: 5),
                  Text(
                    // vehicle.driverName.isEmpty ? "" : vehicle.driverName,
                    vehicle.expDescr,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontFamily: 'Poppins',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: Row(
                children: [
                  Icon(Icons.more_horiz, color: Colors.white, size: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConfirmationDialog extends StatelessWidget {
  final Vehicle vehicle;

  const ConfirmationDialog({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    String message = "";
    if (!vehicle.isBanned && vehicle.isIdle) {
      message =
          "Apakah Anda ingin mengaktifkan kendaraan dengan plat ${vehicle.expDescr} plat nomor ${vehicle.vehicleID}";
    } else {
      message =
          "Kendaraan dengan plat ${vehicle.expDescr} plat nomor ${vehicle.vehicleID}";
    }
    return AlertDialog(
      title: Text(
        (!vehicle.isBanned)
            ? (vehicle.isIdle)
                ? 'Konfirmasi'
                : 'Informasi'
            : 'Informasi',
      ),
      content: Text(message, style: Theme.of(context).textTheme.labelMedium),
      actions: <Widget>[
        if (!vehicle.isBanned) ...[
          if (vehicle.isIdle) ...[
            TextButton(
              child: Text(
                "No",
                style: TextStyle(
                  fontFamily: "Poppins",
                  fontSize: 12,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),

            BlocConsumer<UpdateVehicleStatusBloc, UpdateVehicleStatusState>(
              listener: (context, state) {
                if (state is UpdateVehicleStatusSuccess) {
                  Navigator.of(context).pop(true);
                } else if (state is UpdateVehicleStatusFailure) {
                  Navigator.of(context).pop(false);
                }
              },
              builder: (context, state) {
                if (state is UpdateVehicleStatusLoading) {
                  return CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  );
                } else {
                  return TextButton(
                    child: Text(
                      "Yes",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 12,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    onPressed: () {
                      context.read<UpdateVehicleStatusBloc>().add(
                        UpdateVehicleToReady(vehicleID: vehicle.vehicleID),
                      );
                    },
                  );
                }
              },
            ),
          ],
        ],
      ],
    );
  }
}
