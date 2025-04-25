import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:vivakencanaekspedisi/bloc/expedition/search-filter-vehicle/search_filter_vehicle_bloc.dart';
import 'package:vivakencanaekspedisi/bloc/expedition/user-expedition/user_expedition_bloc.dart';
import 'package:vivakencanaekspedisi/models/errors/custom_exception.dart';
import 'package:vivakencanaekspedisi/models/user.dart';
import 'package:vivakencanaekspedisi/models/vehicle.dart';

import '../../bloc/auth/authentication/authentication_bloc.dart';
import '../../bloc/auth/logout/logout_bloc.dart';
import '../../bloc/expedition/list-vehicle/list_vehicle_bloc.dart';
import '../../bloc/expedition/list_vehicle_type/list_vehicle_type_bloc.dart';
import '../../bloc/expedition/update-vehicle-status/update_vehicle_status_bloc.dart';
import '../../data/repository/auth_repository.dart';
import '../../data/repository/expedition_repository.dart';
import '../../data/repository/list_vehicle_type_repository.dart';
import '../../utils/string_util.dart';
import '../widgets/base_pop_up.dart';

class AdminEkspedisiDashboardScreen extends StatelessWidget {
  const AdminEkspedisiDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expeditionRepository = context.read<ExpeditionRepository>();
    final vehicleTypeRepository = context.read<VehicleTypeRepository>();
    final authRepository = context.read<AuthRepository>();
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (context) =>
                  ListVehicleBloc(expeditionRepository: expeditionRepository),
        ),
        BlocProvider(
          create:
              (context) => UserExpeditionBloc(
                expeditionRepository: expeditionRepository,
              ),
        ),
        BlocProvider(
          create:
              (context) => ListVehicleTypeBloc(
                vehicleTypeRepository: vehicleTypeRepository,
              ),
        ),
        BlocProvider(create: (context) => SearchFilterVehicleBloc([])),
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
  Timer? _debounce;
  late final User user;

  @override
  void initState() {
    final authState = context.read<AuthenticationBloc>().state as Authenticated;
    user = authState.user;
    context.read<ListVehicleBloc>().add(LoadListVehicle(userId: user.userID));
    context.read<ListVehicleTypeBloc>().add(LoadListVehicleType());
    context.read<UserExpeditionBloc>().add(LoadUserExpedition());
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 10), (timer) async {
      context.read<ListVehicleBloc>().add(
        StartLongPollingListVehicle(userId: user.userID),
      );
    });
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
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
                if (state is LogoutSuccess) {
                  BlocProvider.of<AuthenticationBloc>(
                    context,
                  ).add(SetAuthenticationStatus(isAuthenticated: false));
                } else if (state is LogoutFailure) {
                  if (state.exception is UnauthorizedException) {
                    context.read<AuthenticationBloc>().add(
                      SetAuthenticationStatus(isAuthenticated: false),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Unknown error, please contact admin"),
                      ),
                    );
                  }
                }
              },
              builder: (context, state) {
                return GestureDetector(
                  onTap: () {
                    showDialog<bool>(
                      context: context,
                      builder: (BuildContext childContext) {
                        return BasePopUpDialog(
                          noText: "Tidak",
                          yesText: "Ya",
                          onNoPressed: () {},
                          onYesPressed: () {
                            if (state is! LogoutLoading) {
                              context.read<LogoutBloc>().add(LogoutPressed());
                            }
                          },
                          question:
                              "Apakah Anda yakin ingin keluar dari aplikasi?",
                        );
                      },
                    );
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
        child: BlocConsumer<ListVehicleBloc, ListVehicleState>(
          listener: (context, state) {
            if (state is ListVehicleLoadFailure &&
                state.exception is UnauthorizedException) {
              context.read<AuthenticationBloc>().add(
                SetAuthenticationStatus(isAuthenticated: false),
              );
            }
          },
          builder: (context, state) {
            if (state is ListVehicleLoadSuccess) {
              context.read<SearchFilterVehicleBloc>().add(
                SetInitialVehicle(vehicles: state.vehicles),
              );
            }
            return Builder(
              builder: (context) {
                return CustomScrollView(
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
                                  padding: EdgeInsets.only(
                                    bottom: 16.0.w,
                                    top: 10.0.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withValues(
                                          alpha: 0.3,
                                        ),
                                        blurRadius: 5,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      BlocBuilder<
                                        AuthenticationBloc,
                                        AuthenticationState
                                      >(
                                        builder: (context, authState) {
                                          if (authState is Authenticated) {
                                            return Container(
                                              child: BlocBuilder<
                                                UserExpeditionBloc,
                                                UserExpeditionState
                                              >(
                                                builder: (context, state) {
                                                  if (state
                                                      is UserExpeditionLoading) {
                                                    return Center(
                                                      child:
                                                          CircularProgressIndicator(),
                                                    );
                                                  } else if (state
                                                      is UserExpeditionLoadSuccess) {
                                                    return Text(
                                                      "${StringUtils.toCapitalCase(state.userExpedition.expDescription)}${(state.userExpedition.expDescription.isNotEmpty == true && authState.user.name1.isNotEmpty == true) ? ' - ' : ''}${StringUtils.toCapitalCase(authState.user.name1)}",
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                        fontSize: 14,
                                                        fontFamily: 'Poppins',
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    );
                                                  }
                                                  return Container();
                                                },
                                              ),
                                            );
                                          } else {
                                            return Container();
                                          }
                                        },
                                      ),
                                      SizedBox(height: 10.w),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              BuildSection(
                                                title: 'Tersedia',
                                                color: Color(0xffD9D9D9),
                                                value: state.iddleVehicleCount,
                                              ),
                                              SizedBox(height: 16.0),
                                              BuildSection(
                                                title: 'Kirim',
                                                color: Color(0xff1700E5),
                                                value:
                                                    state.deliveryVehicleCount,
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              BuildSection(
                                                title: 'Siap',
                                                color: Color(0xff66ED12),
                                                value: state.readyVehicleCount,
                                              ),
                                              SizedBox(height: 16.0),
                                              BuildSection(
                                                title: 'Blokir',
                                                color: Color(0xffFF0000),
                                                value: state.bannedVehicleCount,
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              BuildSection(
                                                title: 'Muat',
                                                color: Color(0xffFFD301),
                                                value:
                                                    state.loadingVehicleCount,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.0),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withValues(
                                              alpha: 0.2,
                                            ),
                                            blurRadius: 5,
                                            offset: Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      height: 40,
                                      child: TextField(
                                        onChanged: (value) {
                                          if (_debounce?.isActive ?? false) {
                                            _debounce?.cancel();
                                          }
                                          _debounce = Timer(
                                            const Duration(milliseconds: 400),
                                            () {
                                              BlocProvider.of<
                                                SearchFilterVehicleBloc
                                              >(context).add(
                                                SearchFilterVehicle(
                                                  query: value,
                                                ),
                                              );
                                            },
                                          );
                                        },

                                        style:
                                            Theme.of(
                                              context,
                                            ).textTheme.labelSmall,
                                        decoration: InputDecoration(
                                          hintText: 'Search',
                                          hintStyle:
                                              Theme.of(
                                                context,
                                              ).textTheme.labelSmall,
                                          prefixStyle:
                                              Theme.of(
                                                context,
                                              ).textTheme.labelSmall,
                                          suffixStyle:
                                              Theme.of(
                                                context,
                                              ).textTheme.labelSmall,
                                          prefixIcon: Icon(Icons.search),
                                          border: InputBorder.none,
                                          contentPadding: EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  SizedBox(
                                    height: 40,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        final searchFilterBloc =
                                            context
                                                .read<
                                                  SearchFilterVehicleBloc
                                                >();

                                        final ListVehicleBloc =
                                            context.read<ListVehicleTypeBloc>();
                                        showDialog(
                                          context: context,
                                          builder:
                                              (_) => MultiBlocProvider(
                                                providers: [
                                                  BlocProvider.value(
                                                    value: searchFilterBloc,
                                                  ),
                                                  BlocProvider.value(
                                                    value: ListVehicleBloc,
                                                  ),
                                                ],
                                                child: FilterDialog(
                                                  // currentFilter: _filterStatus,
                                                  // onFilterChanged: _onFilterChanged,
                                                ),
                                              ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Theme.of(context).primaryColor,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.sort,
                                        color: Colors.white,
                                      ),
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
                        child: Builder(
                          builder: (context) {
                            if (state is ListVehicleLoading) {
                              return Center(child: CircularProgressIndicator());
                            } else if (state is ListVehicleLoadSuccess ||
                                state is ListVehicleLoadFailure) {
                              return BlocBuilder<
                                SearchFilterVehicleBloc,
                                SearchFilterVehicleState
                              >(
                                builder: (context, state) {
                                  return GridView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 2,
                                          crossAxisSpacing: 10.0,
                                          mainAxisSpacing: 10.0,
                                          childAspectRatio: 0.80,
                                        ),
                                    // itemCount: state.vehicles.length,
                                    itemCount: state.vehicles.length,
                                    itemBuilder: (context, index) {
                                      return BuildGridItem(
                                        // vehicle: state.vehicles[index],
                                        vehicle: state.vehicles[index],
                                      );
                                    },
                                  );
                                },
                              );
                            }
                            return Container();
                          },
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class FilterDialog extends StatelessWidget {
  const FilterDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Select Filter Status"),
      content: SingleChildScrollView(
        // Membuat konten scrollable
        child: BlocBuilder<SearchFilterVehicleBloc, SearchFilterVehicleState>(
          builder: (context, state) {
            final groupValue = state.selectedFilter;
            final groupTypeValue = state.selectedType;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Status"),
                RadioListTile(
                  title: Text("Semua"),
                  value: 'Semua',
                  groupValue: groupValue,
                  onChanged: (value) {
                    context.read<SearchFilterVehicleBloc>().add(
                      SearchFilterVehicle(
                        query: state.query,
                        status: 'Semua',
                        type: state.selectedType,
                      ),
                    );
                  },
                ),
                RadioListTile(
                  title: Text("Tersedia"),
                  value: 'Tersedia',
                  groupValue: groupValue,
                  onChanged: (value) {
                    context.read<SearchFilterVehicleBloc>().add(
                      SearchFilterVehicle(
                        query: state.query,
                        status: 'Tersedia',
                        type: state.selectedType,
                      ),
                    );
                  },
                ),
                RadioListTile(
                  title: Text("Siap"),
                  value: 'Siap',
                  groupValue: groupValue,
                  onChanged: (value) {
                    context.read<SearchFilterVehicleBloc>().add(
                      SearchFilterVehicle(
                        query: state.query,
                        status: 'Siap',
                        type: state.selectedType,
                      ),
                    );
                  },
                ),
                RadioListTile(
                  title: Text("Kirim"),
                  value: 'Kirim',
                  groupValue: groupValue,
                  onChanged: (value) {
                    context.read<SearchFilterVehicleBloc>().add(
                      SearchFilterVehicle(
                        query: state.query,
                        status: 'Kirim',
                        type: state.selectedType,
                      ),
                    );
                  },
                ),
                RadioListTile(
                  title: Text("Muat"),
                  value: 'Muat',
                  groupValue: groupValue,
                  onChanged: (value) {
                    context.read<SearchFilterVehicleBloc>().add(
                      SearchFilterVehicle(
                        query: state.query,
                        status: 'Muat',
                        type: state.selectedType,
                      ),
                    );
                  },
                ),
                RadioListTile(
                  title: Text("Blokir"),
                  value: 'Blokir',
                  groupValue: groupValue,
                  onChanged: (value) {
                    context.read<SearchFilterVehicleBloc>().add(
                      SearchFilterVehicle(
                        query: state.query,
                        status: 'Blokir',
                        type: state.selectedType,
                      ),
                    );
                  },
                ),

                BlocBuilder<ListVehicleTypeBloc, ListVehicleTypeState>(
                  builder: (context, typeState) {
                    if (typeState is ListVehicleTypeLoading) {
                      return CircularProgressIndicator();
                    } else if (typeState is ListVehicleTypeLoadSuccess) {
                      return Column(
                        children: [
                          Text("Tipe"),
                          RadioListTile(
                            title: Text("Semua"),
                            value: "Semua",
                            groupValue: groupTypeValue,
                            onChanged: (value) {
                              context.read<SearchFilterVehicleBloc>().add(
                                SearchFilterVehicle(
                                  query: state.query,
                                  status: state.selectedFilter,
                                  type: "Semua",
                                ),
                              );
                            },
                          ),
                          ...typeState.listVehicleType
                              .map(
                                (e) => RadioListTile(
                                  title: Text(e.str1),
                                  value: e.str1,
                                  groupValue: groupTypeValue,
                                  onChanged: (value) {
                                    context.read<SearchFilterVehicleBloc>().add(
                                      SearchFilterVehicle(
                                        query: state.query,
                                        status: state.selectedFilter,
                                        type: e.str1,
                                      ),
                                    );
                                  },
                                ),
                              )
                              .toList(),
                        ],
                      );
                    }
                    if (state is ListVehicleTypeLoadFailure) {
                      return Text("Fail to Load Vehicle Type");
                    } else {
                      return Container();
                    }
                  },
                ),
              ],
            );
          },
        ),
      ),
      actions: [
        TextButton(
          child: Text('Close'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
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
      return 'Siap';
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
  final int value;

  const BuildSection({
    super.key,
    required this.title,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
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
              title,
              style: TextStyle(
                fontFamily: "FE-Font",
                fontSize: 10,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 2),
            Text(
              value.toString(),
              style: Theme.of(context).textTheme.displaySmall,
            ),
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
        final authState =
            context.read<AuthenticationBloc>().state as Authenticated;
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
                child:
                    (vehicle.isIdle)
                        ? ReadyConfirmationDialog(vehicle: vehicle)
                        : ResetToIdleDialog(vehicle: vehicle),
              );
            },
          );

          if (reload != null && context.mounted) {
            if (reload) {
              context.read<ListVehicleBloc>().add(
                LoadListVehicle(userId: authState.user.userID),
              );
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
              top: 5,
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
                width: 70,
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
                    vehicle.vehicleType,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    vehicle.vehicleID,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black, fontSize: 12),
                  ),

                  Text(
                    vehicle.driverName.trim().isEmpty
                        ? vehicle.expDescr
                        : vehicle.driverName.trim(),
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 12,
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

class ReadyConfirmationDialog extends StatelessWidget {
  final Vehicle vehicle;

  const ReadyConfirmationDialog({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    String kapasitas = vehicle.capacity!.replaceAll(
      RegExp(r'kapasitas', caseSensitive: false),
      '',
    );

    String message = "";
    if (!vehicle.isBanned && vehicle.isIdle) {
      message =
          "Apakah Anda ingin mengubah status menjadi ready (siap) kendaraan dengan informasi: ";
    } else {
      message = "Kendaraan dengan";
    }

    return AlertDialog(
      title: Text(
        (!vehicle.isBanned)
            ? (vehicle.isIdle)
                ? 'Konfirmasi'
                : 'Informasi'
            : 'Informasi',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins',
            ),
          ),

          if (!vehicle.isBanned && vehicle.isIdle) ...[
            SizedBox(height: 10),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Driver : ',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  TextSpan(
                    text:
                        vehicle.driverName.trim().isEmpty
                            ? vehicle.expDescr
                            : vehicle.driverName.trim(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),

            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Plat Nomor : ',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  TextSpan(
                    text: '${vehicle.vehicleID} ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Kapasitas : ',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  TextSpan(
                    text: '$kapasitas',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            RichText(
              text: TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: 'Tipe Kendaraan : ',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black,
                      fontFamily: 'Poppins',
                    ),
                  ),
                  TextSpan(
                    text: vehicle.vehicleType,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        if (!vehicle.isBanned) ...[
          if (vehicle.isIdle) ...[
            TextButton(
              child: Text(
                "Tidak",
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
                      "Ya",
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

class ResetToIdleDialog extends StatelessWidget {
  final Vehicle vehicle;

  const ResetToIdleDialog({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    String kapasitas = vehicle.capacity!.replaceAll(
      RegExp(r'kapasitas', caseSensitive: false),
      '',
    );
    String message = "";
    if (!vehicle.isBanned && vehicle.isReady) {
      message =
          "Apakah Anda ingin mengubah status menjadi idle (tersedia) kendaraan dengan Informasi:";
    } else {
      message = "Kendaraan dengan Informasi:";
    }
    return AlertDialog(
      title: Text(
        (!vehicle.isBanned)
            ? (vehicle.isReady)
                ? 'Konfirmasi'
                : 'Informasi'
            : 'Informasi',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins',
            ),
          ),

          SizedBox(height: 10),
          RichText(
            text: TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: 'Driver : ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
                TextSpan(
                  text:
                      vehicle.driverName.trim().isEmpty
                          ? vehicle.expDescr
                          : vehicle.driverName.trim(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),

          RichText(
            text: TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: 'Plat Nomor : ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
                TextSpan(
                  text: '${vehicle.vehicleID} ',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: 'Kapasitas : ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
                TextSpan(
                  text: '$kapasitas',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              children: <TextSpan>[
                TextSpan(
                  text: 'Tipe Kendaraan : ',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black,
                    fontFamily: 'Poppins',
                  ),
                ),
                TextSpan(
                  text: vehicle.vehicleType,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: <Widget>[
        if (!vehicle.isBanned) ...[
          if (vehicle.isReady) ...[
            TextButton(
              child: Text(
                "Tidak",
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
                  // Navigator.of(context).pop(false);
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Unknown Error")));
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
                      "Ya",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontSize: 12,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    onPressed: () {
                      context.read<UpdateVehicleStatusBloc>().add(
                        UpdateVehicleToIdle(vehicleID: vehicle.vehicleID),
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
