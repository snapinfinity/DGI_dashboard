import 'package:flutter/material.dart';
import 'package:dgi_dashboard/screens/auth/widgets/login_email_field_widget.dart';
import 'package:dgi_dashboard/screens/auth/widgets/login_password_field_widget.dart';
import 'package:dgi_dashboard/screens/auth/widgets/login_button_widget.dart';

class LoginFormWidget extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isLoading;
  final VoidCallback onSignIn;

  const LoginFormWidget({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.isLoading,
    required this.onSignIn,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LoginEmailFieldWidget(controller: emailController),
          const SizedBox(height: 20),
          LoginPasswordFieldWidget(
            controller: passwordController,
            onSubmit: onSignIn,
          ),
          const SizedBox(height: 24),
          LoginButtonWidget(isLoading: isLoading, onPressed: onSignIn),
        ],
      ),
    );
  }
}
