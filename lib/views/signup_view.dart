import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/auth_controller.dart';
import '../widgets/app_text_field.dart';
import '../widgets/auth_page.dart';
import '../widgets/primary_button.dart';
import '../widgets/round_back_button.dart';

class SignupView extends StatelessWidget {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    // Back is blocked while the account is being created.
    return Obx(() => PopScope(
          canPop: !auth.isLoading.value,
          child: _page(auth),
        ));
  }

  Widget _page(AuthController auth) {
    void goBack() {
      if (!auth.isLoading.value) Get.back();
    }

    return AuthPage(
      question: 'Already have an account?',
      action: 'Login',
      onAction: goBack,
      children: [
        RoundBackButton(onPressed: goBack),
        const SizedBox(height: 16),
        const Text('Create account',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Join BookNest and save the books you love.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        Obx(() => AppTextField(
              controller: auth.name,
              label: 'Full name',
              hint: 'Enter your full name',
              icon: Icons.person_outline,
              errorText: auth.nameError.value,
              keyboardType: TextInputType.name,
            )),
        Obx(() => AppTextField(
              controller: auth.email,
              label: 'Email',
              hint: 'Enter your email',
              icon: Icons.mail_outline,
              errorText: auth.emailError.value,
              keyboardType: TextInputType.emailAddress,
            )),
        Obx(() => AppTextField(
              controller: auth.password,
              label: 'Password',
              hint: 'At least 6 characters',
              icon: Icons.lock_outline,
              errorText: auth.passwordError.value,
              obscure: auth.hidePassword.value,
              onToggleVisibility: auth.hidePassword.toggle,
            )),
        Obx(() => AppTextField(
              controller: auth.confirmPassword,
              label: 'Confirm password',
              hint: 'Re-enter your password',
              icon: Icons.lock_outline,
              errorText: auth.confirmError.value,
              obscure: auth.hideConfirmPassword.value,
              onToggleVisibility: auth.hideConfirmPassword.toggle,
              onSubmitted: auth.register,
            )),
        const SizedBox(height: 8),
        Obx(() => PrimaryButton(
              label: 'Sign Up',
              isLoading: auth.isLoading.value,
              onPressed: auth.register,
            )),
      ],
    );
  }
}
