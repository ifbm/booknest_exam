import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Loading, empty and error states.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.title,
    this.icon,
    this.message,
    this.onRetry,
    this.isError = false,
  });

  /// Without an icon a progress indicator is shown.
  final IconData? icon;
  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon == null)
              const CircularProgressIndicator(strokeWidth: 3)
            else
              CircleAvatar(
                radius: 32,
                backgroundColor:
                    isError ? AppColors.errorSoft : AppColors.primarySoft,
                child: Icon(icon,
                    size: 28,
                    color: isError ? AppColors.error : AppColors.primary),
              ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(120, 44),
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
