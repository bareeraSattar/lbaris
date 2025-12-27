import 'package:flutter/material.dart';
import 'package:lbaris/auth_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _loading
            ? const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: () async {
                  setState(() => _loading = true);
                  await _authService.signInWithGoogle();
                  setState(() => _loading = false);
                },
                child: const Text("Sign in with Google"),
              ),
      ),
    );
  }
}
