import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      onPressed: onPressed ?? () => Get.back(),
      style: IconButton.styleFrom(
        fixedSize: const Size(40, 40),
        backgroundColor: AppColors.surface,
      ),
      icon: const Icon(Icons.arrow_back,
          size: 20, color: AppColors.textPrimary),
    );
  }
}
