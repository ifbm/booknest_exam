import 'package:get/get.dart';

import '../models/user_model.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../views/home_view.dart';
import '../views/login_view.dart';
import '../widgets/app_toast.dart';
import 'auth_controller.dart';
import 'books_controller.dart';
import 'favorites_controller.dart';
import 'home_controller.dart';

/// Owns the signed-in user: restores, starts and ends the session.
class SessionController extends GetxController {
  SessionController(this._api, this._storage);

  final ApiService _api;
  final StorageService _storage;

  final user = Rxn<UserModel>();
  final restoreError = RxnString();

  @override
  void onInit() {
    super.onInit();
    _api.onUnauthorized = _onUnauthorized;
  }

  /// Run by the splash screen.
  Future<void> restore() async {
    restoreError.value = null;
    final minimumSplash = Future<void>.delayed(const Duration(seconds: 1));
    final token = await _storage.readToken();
    if (token == null) {
      await _storage.clear();
      await minimumSplash;
      Get.offAll(() => const LoginView());
      return;
    }
    _api.token = token;
    try {
      final me = await _api.me();
      await minimumSplash;
      _enterHome(me);
    } on ApiException catch (e) {
      // A 401 is handled by _onUnauthorized. Anything else can be retried.
      if (!e.isUnauthorized) restoreError.value = e.message;
    }
  }

  Future<void> start(String token, UserModel me,
      {required bool remember}) async {
    _api.token = token;
    if (remember) {
      await _storage.saveSession(token);
    } else {
      await _storage.clear();
    }
    _enterHome(me);
  }

  Future<void> logout({String? message}) async {
    _api.token = null;
    await _storage.clear();
    Get.find<BooksController>().reset();
    Get.find<FavoritesController>().reset();
    Get.find<AuthController>().resetForms();
    Get.offAll(() => const LoginView());
    user.value = null;
    if (message != null) AppToast.show(message);
  }

  void _onUnauthorized() =>
      logout(message: 'Your session has expired. Please log in again.');

  void _enterHome(UserModel me) {
    user.value = me;
    Get.find<HomeController>().tabIndex.value = 0;
    Get.find<BooksController>().loadFirstPage();
    Get.find<FavoritesController>().load();
    Get.offAll(() => const HomeView());
  }
}
