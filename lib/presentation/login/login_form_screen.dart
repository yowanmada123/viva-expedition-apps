import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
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
        appBar: AppBar(title: Text('Login')),
        body: Padding(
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
                  return Center(child: Text('Welcome, ${state.user.username}'));
                }

                return Column(
                  children: [
                    // Username field
                    TextField(
                      controller: usernameController,
                      decoration: InputDecoration(labelText: 'Username'),
                    ),
                    SizedBox(height: 20),
                    // Password field
                    TextField(
                      controller: passwordController,
                      decoration: InputDecoration(labelText: 'Password'),
                      obscureText: true,
                    ),
                    SizedBox(height: 20),
                    // Shif field
                    TextField(
                      controller: shifController,
                      decoration: InputDecoration(labelText: 'Shif'),
                    ),
                    SizedBox(height: 30),
                    // Login button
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
                      child: Text('Login'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
