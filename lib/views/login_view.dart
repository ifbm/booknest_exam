import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_page.dart';
import '../widgets/primary_button.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return AuthPage(
      question: "Don't have an account?",
      action: 'Sign Up',
      onAction: auth.openSignUp,
      children: [
        const AppLogo(size: 56),
        const SizedBox(height: 24),
        const Text('Welcome back',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Log in to continue discovering books.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        Obx(() => AppTextField(
              controller: auth.loginEmail,
              label: 'Email',
              hint: 'Enter your email',
              icon: Icons.mail_outline,
              errorText: auth.loginEmailError.value,
              keyboardType: TextInputType.emailAddress,
            )),
        Obx(() => AppTextField(
              controller: auth.loginPassword,
              label: 'Password',
              hint: 'Enter your password',
              icon: Icons.lock_outline,
              errorText: auth.loginPasswordError.value,
              obscure: auth.hideLoginPassword.value,
              onToggleVisibility: auth.hideLoginPassword.toggle,
              onSubmitted: auth.login,
            )),
        Obx(() => InkWell(
              onTap: auth.rememberMe.toggle,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    value: auth.rememberMe.value,
                    onChanged: (v) => auth.rememberMe.value = v ?? false,
                  ),
                  const Text('Remember Me', style: TextStyle(fontSize: 13)),
                  const SizedBox(width: 8),
                ],
              ),
            )),
        const SizedBox(height: 16),
        Obx(() => PrimaryButton(
              label: 'Login',
              isLoading: auth.isLoading.value,
              onPressed: auth.login,
            )),
      ],
    );
  }
}
