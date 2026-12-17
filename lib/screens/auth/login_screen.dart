import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:dgi_dashboard/screens/auth/widgets/login_card_widget.dart';
import 'package:dgi_dashboard/services/user_storage_service.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    // The button is disabled while loading; the Enter key is not.
    if (_isLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);

      try {
        // Sign in with Firebase Authentication
        final userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
            );

        // Save user data to Hive
        if (userCredential.user != null) {
          await UserStorageService.saveUser(
            uid: userCredential.user!.uid,
            email: userCredential.user!.email ?? '',
            displayName: userCredential.user!.displayName,
          );
        }

        if (mounted) {
          setState(() => _isLoading = false);
          // Navigate to dashboard
          Navigator.of(context).pushReplacementNamed('/dashboard');
        }
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);

          String errorMessage = 'An error occurred';
          if (e.code == 'user-not-found') {
            errorMessage = 'No user found with this email';
          } else if (e.code == 'wrong-password') {
            errorMessage = 'Wrong password provided';
          } else if (e.code == 'invalid-email') {
            errorMessage = 'Invalid email address';
          } else if (e.code == 'user-disabled') {
            errorMessage = 'This account has been disabled';
          } else {
            errorMessage = e.message ?? 'Authentication failed';
          }

          Fluttertoast.showToast(
            msg: errorMessage,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: const Color(0xFF1A1A1A),
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          Fluttertoast.showToast(
            msg: 'Error: $e',
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: const Color(0xFF1A1A1A),
            textColor: Colors.white,
            fontSize: 16.0,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoginCardWidget(
        formKey: _formKey,
        emailController: _emailController,
        passwordController: _passwordController,
        isLoading: _isLoading,
        onSignIn: _handleSignIn,
      ),
    );
  }
}
