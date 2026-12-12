import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../views/signup_view.dart';
import '../widgets/app_toast.dart';
import 'session_controller.dart';

/// Login and Sign Up forms.
class AuthController extends GetxController {
  AuthController(this._api);

  final ApiService _api;

  final loginEmail = TextEditingController();
  final loginPassword = TextEditingController();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  final rememberMe = false.obs;
  final hideLoginPassword = true.obs;
  final hidePassword = true.obs;
  final hideConfirmPassword = true.obs;
  final isLoading = false.obs;
  final loginEmailError = RxnString();
  final loginPasswordError = RxnString();
  final nameError = RxnString();
  final emailError = RxnString();
  final passwordError = RxnString();
  final confirmError = RxnString();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<void> login() async {
    if (isLoading.value) return;
    final mail = loginEmail.text.trim();
    final pass = loginPassword.text;
    loginEmailError.value = _checkEmail(mail);
    loginPasswordError.value =
        pass.isEmpty ? 'Please enter your password' : null;
    if (loginEmailError.value != null || loginPasswordError.value != null) {
      return;
    }

    isLoading.value = true;
    try {
      final result = await _api.login(mail, pass);
      await Get.find<SessionController>()
          .start(result.token, result.user, remember: rememberMe.value);
      loginEmail.clear();
      loginPassword.clear();
    } on ApiException catch (e) {
      AppToast.show(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (isLoading.value) return;
    final fullName = name.text.trim();
    final mail = email.text.trim();
    final pass = password.text;

    nameError.value = fullName.isEmpty ? 'Please enter your name' : null;
    emailError.value = _checkEmail(mail);
    passwordError.value =
        pass.length < 6 ? 'Password must be at least 6 characters' : null;
    if (confirmPassword.text.isEmpty) {
      confirmError.value = 'Please confirm your password';
    } else {
      confirmError.value =
          pass == confirmPassword.text ? null : 'Passwords do not match';
    }
    final errors = [nameError, emailError, passwordError, confirmError];
    if (errors.any((e) => e.value != null)) return;

    isLoading.value = true;
    try {
      await _api.register(fullName, mail, pass);
      resetForms();
      loginEmail.text = mail;
      Get.back();
      AppToast.show('Account created. Please log in.');
    } on ApiException catch (e) {
      AppToast.show(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  void openSignUp() {
    if (isLoading.value) return;
    _clearErrors();
    Get.to(() => const SignupView());
  }

  void resetForms() {
    for (final field in [
      loginEmail,
      loginPassword,
      name,
      email,
      password,
      confirmPassword,
    ]) {
      field.clear();
    }
    rememberMe.value = false;
    hideLoginPassword.value = true;
    hidePassword.value = true;
    hideConfirmPassword.value = true;
    _clearErrors();
  }

  void _clearErrors() {
    for (final error in [
      loginEmailError,
      loginPasswordError,
      nameError,
      emailError,
      passwordError,
      confirmError,
    ]) {
      error.value = null;
    }
  }

  String? _checkEmail(String value) {
    if (value.isEmpty) return 'Please enter your email';
    if (!_emailPattern.hasMatch(value)) return 'Enter a valid email address';
    return null;
  }

  @override
  void onClose() {
    loginEmail.dispose();
    loginPassword.dispose();
    name.dispose();
    email.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.onClose();
  }
}
