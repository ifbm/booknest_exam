import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'constants/app_colors.dart';
import 'controllers/auth_controller.dart';
import 'controllers/books_controller.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/home_controller.dart';
import 'controllers/session_controller.dart';
import 'services/api_service.dart';
import 'services/storage_service.dart';
import 'views/splash_view.dart';
import 'widgets/app_toast.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _registerDependencies();
  runApp(const BookNestApp());
}

void _registerDependencies() {
  final api = Get.put(ApiService(), permanent: true);
  final storage = Get.put(StorageService(), permanent: true);
  Get.put(HomeController(), permanent: true);
  Get.put(BooksController(api), permanent: true);
  Get.put(FavoritesController(api, onError: AppToast.show), permanent: true);
  Get.put(AuthController(api), permanent: true);
  Get.put(SessionController(api, storage), permanent: true);
}

class BookNestApp extends StatelessWidget {
  const BookNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color),
        );
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: AppColors.error,
      ),
    );
    return GetMaterialApp(
      title: 'BookNest',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
        scaffoldBackgroundColor: AppColors.background,
        inputDecorationTheme: InputDecorationThemeData(
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          hintStyle:
              const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          prefixIconColor: AppColors.textSecondary,
          border: border(AppColors.border),
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.primary),
          errorBorder: border(AppColors.error),
          focusedErrorBorder: border(AppColors.error),
        ),
        navigationBarTheme: NavigationBarThemeData(
          height: 72,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primarySoft,
          iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
                size: 22,
                color: states.contains(WidgetState.selected)
                    ? AppColors.primary
                    : AppColors.textSecondary,
              )),
          labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: states.contains(WidgetState.selected)
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  )),
        ),
      ),
      home: const SplashView(),
    );
  }
}
