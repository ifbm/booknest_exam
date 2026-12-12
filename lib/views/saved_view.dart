import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/favorites_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/state_message.dart';

class SavedView extends StatelessWidget {
  const SavedView({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = Get.find<FavoritesController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Saved Books',
                  style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Obx(() {
                final count = favorites.books.length;
                return Text(
                  favorites.hasLoaded.value
                      ? '$count saved ${count == 1 ? 'book' : 'books'}'
                      : '',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                );
              }),
            ],
          ),
        ),
        Expanded(child: Obx(() => _content(favorites))),
      ],
    );
  }

  Widget _content(FavoritesController favorites) {
    final error = favorites.error.value;
    if (!favorites.hasLoaded.value && favorites.books.isEmpty) {
      if (error != null) {
        return StateMessage(
          icon: Icons.error_outline,
          isError: true,
          title: "Couldn't load saved books",
          message: error,
          onRetry: favorites.load,
        );
      }
      return const StateMessage(title: 'Loading saved books...');
    }
    if (favorites.books.isEmpty) {
      return const StateMessage(
        icon: Icons.menu_book_outlined,
        title: 'No saved books yet',
        message: 'Tap the bookmark on any book to save it here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      itemCount: favorites.books.length,
      itemBuilder: (context, index) {
        final book = favorites.books[index];
        return BookCard(key: ValueKey(book.id), book: book);
      },
    );
  }
}
