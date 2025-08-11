import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:vivakencanaekspedisi/data/data_providers/shared-preferences/shared_preferences_key.dart';
import 'package:vivakencanaekspedisi/data/data_providers/shared-preferences/shared_preferences_manager.dart';
import 'package:vivakencanaekspedisi/data/repository/auth_repository.dart';
import 'package:flutter_keyboard_visibility/flutter_keyboard_visibility.dart';

import '../../bloc/auth/authentication/authentication_bloc.dart';
import '../../bloc/auth/login-form/login_form_bloc.dart';

class LoginFormScreen extends StatelessWidget {
  const LoginFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authRepository = context.read<AuthRepository>();

    return BlocProvider(
      create: (context) => LoginFormBloc(authRepository),
      child: LoginForm(),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  // final TextEditingController shifController = TextEditingController();

  bool rememberMe = true;

  @override
  void initState() {
    super.initState();
    _loadRememberedLogin();
  }

  void _loadRememberedLogin() async {
    final pref = SharedPreferencesManager(
      key: SharedPreferencesKey.loginRememberKey,
    );
    final data = await pref.read();
    if (data != null) {
      final decoded = json.decode(data);
      usernameController.text = decoded['username'];
      passwordController.text = decoded['password'];
      setState(() {
        rememberMe = true;
      });
    } else {
      setState(() {
        rememberMe = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceSize = MediaQuery.of(context).size;
    return KeyboardDismissOnTap(
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: deviceSize.height),
              child: Padding(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: deviceSize.height * 0.05),
                    Center(
                      child: Image.asset(
                        'assets/images/viva-logo.png',
                        width: 200.w,
                        height: 200.w,
                      ),
                    ),
                    TextField(
                      controller: usernameController,
                      decoration: InputDecoration(
                        hintText: 'Username',
                        hintStyle: TextStyle(fontSize: 14),
                        isCollapsed: true,
                      ),
                    ),
                    SizedBox(height: 20.w),
                    TextField(
                      controller: passwordController,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: TextStyle(fontSize: 14),
                        isCollapsed: true,
                      ),
                      obscureText: true,
                    ),

                    Row(
                      children: [
                        Checkbox(
                          value: rememberMe,
                          onChanged: (value) {
                            setState(() {
                              rememberMe = value!;
                            });
                          },
                        ),
                        const Text("Remember Me"),
                      ],
                    ),

                    SizedBox(height: 30.w),
                    BlocConsumer<LoginFormBloc, LoginFormState>(
                      listener: (context, state) {
                        if (state is LoginFormError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(state.message),
                              duration: Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              backgroundColor: Color(0xffEB5757),
                            ),
                          );
                        } else if (state is LoginFormSuccess) {
                          if (rememberMe) {
                            SharedPreferencesManager(
                              key: SharedPreferencesKey.loginRememberKey,
                            ).write(
                              json.encode({
                                'username': usernameController.text,
                                'password': passwordController.text,
                              }),
                            );
                          } else {
                            SharedPreferencesManager(
                              key: SharedPreferencesKey.loginRememberKey,
                            ).clear();
                          }
                          BlocProvider.of<AuthenticationBloc>(context).add(
                            SetAuthenticationStatus(
                              isAuthenticated: true,
                              user: state.user,
                            ),
                          );
                        }
                      },
                      builder: (context, state) {
                        return ElevatedButton(
                          onPressed: () {
                            if (state is! LoginFormLoading) {
                              final username = usernameController.text;
                              final password = passwordController.text;
                              // final shif = shifController.text;
                              if (username.isEmpty || password.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Username atau password kosong',
                                    ),
                                    duration: Duration(seconds: 2),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    backgroundColor: Color(0xffEB5757),
                                  ),
                                );
                                return;
                              }
                              context.read<LoginFormBloc>().add(
                                LoginFormSubmitted(
                                  username: username,
                                  password: password,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, 50.w),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            backgroundColor: Theme.of(context).primaryColor,
                          ),
                          child: Builder(
                            builder: (BuildContext context) {
                              if (state is LoginFormLoading) {
                                return CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                );
                              } else {
                                return Text(
                                  'Login',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 100.w),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
