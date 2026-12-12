import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/favorites_controller.dart';
import '../models/book_model.dart';
import 'primary_button.dart';

/// Save / remove control. With [expanded] it is a full-width button.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.book, this.expanded = false});

  final BookModel book;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final favorites = Get.find<FavoritesController>();
    return Obx(() {
      final saved = favorites.isSaved(book.id);
      final busy = favorites.pendingIds.contains(book.id);
      final onPressed = busy ? null : () => favorites.toggle(book);

      if (!expanded) {
        return IconButton(
          tooltip: saved ? 'Remove from saved' : 'Save book',
          onPressed: onPressed,
          style: IconButton.styleFrom(
            fixedSize: const Size(40, 40),
            backgroundColor:
                saved ? AppColors.primarySoft : AppColors.background,
          ),
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                  size: 20,
                  color:
                      saved ? AppColors.primary : AppColors.textSecondary),
        );
      }
      if (!saved) {
        return PrimaryButton(
            label: 'Save Book', isLoading: busy, onPressed: onPressed);
      }
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
          child: busy
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Text('Remove from Saved',
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      );
    });
  }
}
