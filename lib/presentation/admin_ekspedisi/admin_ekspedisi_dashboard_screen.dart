import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../../bloc/expedition/list-vehicle/list_vehicle_bloc.dart';
import '../../data/repository/expedition_repository.dart';
import '../widgets/confirmation_dialog.dart';

class AdminEkspedisiDashboardScreen extends StatelessWidget {
  const AdminEkspedisiDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expeditionRepository = context.read<ExpeditionRepository>();

    return BlocProvider(
      create:
          (context) =>
              ListVehicleBloc(expeditionRepository: expeditionRepository),
      child: const AdminEkspedisiDashboardView(),
    );
  }
}

class AdminEkspedisiDashboardView extends StatelessWidget {
  const AdminEkspedisiDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ListVehicleBloc>().add(LoadListVehicle());

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Driver',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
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
                                color: Colors.grey.withOpacity(0.3),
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
                                    color: Colors.grey.withOpacity(0.2),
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
                          return BuildGridItem(
                            title: getStatusVehicle(
                              state.vehicles[index].availability,
                            ),
                            imagePath: getImagePath(
                              state.vehicles[index].availability,
                            ),
                            color: Colors.blue,
                            plate: state.vehicles[index].vehicleID,
                            name: state.vehicles[index].expDescr,
                            activeFlag: state.vehicles[index].activeFlag,
                          );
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

String getImagePath(String availability) {
  switch (availability) {
    case 'I':
      return 'assets/svg/iddle.svg';
    case 'R':
      return 'assets/svg/ready.svg';
    case 'D':
      return 'assets/svg/otw.svg';
    // case 'L':
    //   return 'assets/svg/load.svg';
    default:
      return 'assets/svg/load.svg'; // Fallback in case no match is found
  }
}

String getStatusVehicle(String availability) {
  switch (availability) {
    case 'I':
      return 'Tersedia';
    case 'R':
      return 'Siap';
    case 'D':
      return 'Kirim';
    // case 'L':
    //   return 'Load';
    default:
      return 'Muat'; // Fallback in case no match is found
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
  final String title;
  final String imagePath;
  final Color color;
  final String plate;
  final String name;
  final String activeFlag;

  const BuildGridItem({
    super.key,
    required this.title,
    required this.imagePath,
    required this.color,
    required this.plate,
    required this.name,
    required this.activeFlag,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (activeFlag == "Y") {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return ConfirmationDialog(
                question: 'Apakah Anda ingin mengaktifkan kendaraan',
                yesText: 'Ya',
                noText: 'Tidak',
                onYesPressed: () {},
                onNoPressed: () {
                  print('Tombol Tidak ditekan');
                },
              );
            },
          );
        } else if (activeFlag == "N") {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Driver dibanned'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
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
                  Text(title, style: Theme.of(context).textTheme.displaySmall),
                  SizedBox(width: 5),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ],
              ),
            ),

            Center(child: SvgPicture.asset(imagePath, width: 80, height: 80)),
            Positioned(
              bottom: 15,
              left: 10,
              right: 10,
              child: Column(
                children: [
                  Text(
                    plate,
                    style: TextStyle(color: Colors.black, fontSize: 14),
                  ),
                  SizedBox(height: 5),
                  Text(
                    name,
                    style: TextStyle(color: Colors.black, fontSize: 14),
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
