import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/session_controller.dart';
import '../widgets/app_logo.dart';
import '../widgets/state_message.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SessionController>(
      initState: (_) => WidgetsBinding.instance.addPostFrameCallback(
          (_) => Get.find<SessionController>().restore()),
      builder: (session) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              children: [
                const Spacer(),
                const AppLogo(size: 88),
                const SizedBox(height: 16),
                const Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Book'),
                    TextSpan(
                        text: 'Nest',
                        style: TextStyle(color: AppColors.primary)),
                  ]),
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text('Discover Your Next Read',
                    style: TextStyle(color: AppColors.textSecondary)),
                SizedBox(
                  height: 300,
                  child: Obx(() {
                    final error = session.restoreError.value;
                    if (error != null) {
                      return StateMessage(
                        icon: Icons.error_outline,
                        isError: true,
                        title: "Can't reach BookNest",
                        message: error,
                        onRetry: session.restore,
                      );
                    }
                    return const Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 28,
                          height: 28,
                          child: CircularProgressIndicator(strokeWidth: 3),
                        ),
                        SizedBox(height: 12),
                        Text('Checking your session...',
                            style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary)),
                        SizedBox(height: 40),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
