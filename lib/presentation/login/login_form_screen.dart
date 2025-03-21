import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:vivasuperapps/presentation/admin_ekspedisi/admin_ekspedisi_dashboard_screen.dart';
import '../../bloc/auth/login-form/login_form_bloc.dart';
import '../../data/data_providers/rest_api/auth_rest.dart';

class LoginFormScreen extends StatelessWidget {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController shifController = TextEditingController();

  LoginFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginFormBloc(AuthRest(http.Client())),
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: BlocListener<LoginFormBloc, LoginFormState>(
              listener: (context, state) {
                if (state is LoginFormError) {
                  usernameController.clear();
                  passwordController.clear();
                  shifController.clear();
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              child: BlocBuilder<LoginFormBloc, LoginFormState>(
                builder: (context, state) {
                  if (state is LoginFormLoading) {
                    return Center(child: CircularProgressIndicator());
                  } else if (state is LoginFormSuccess) {
                    // Navigate to the dashboard screen after successful login
                    Future.delayed(Duration.zero, () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => AdminEkspedisiDashboardScreen(),
                        ),
                      );
                    });
                    return SizedBox(); // Return an empty widget while navigating
                  }

                  // Return login form if state is neither loading nor success
                  return Column(
                    children: [
                      Center(
                        child: Image.asset(
                          'assets/images/viva-logo.png',
                          width: 200,
                          height: 200,
                        ),
                      ),
                      TextField(
                        controller: usernameController,
                        decoration: InputDecoration(labelText: 'Username'),
                      ),
                      SizedBox(height: 20),
                      TextField(
                        controller: passwordController,
                        decoration: InputDecoration(labelText: 'Password'),
                        obscureText: true,
                      ),
                      SizedBox(height: 20),
                      TextField(
                        controller: shifController,
                        decoration: InputDecoration(labelText: 'Shif'),
                      ),
                      SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: () {
                          final username = usernameController.text;
                          final password = passwordController.text;
                          final shif = shifController.text;
                          context.read<LoginFormBloc>().add(
                            LoginFormSubmitted(
                              username: username,
                              password: password,
                              shif: shif,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text('Login'),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
