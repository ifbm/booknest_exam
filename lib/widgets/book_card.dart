import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../models/book_model.dart';
import '../views/book_details_view.dart';
import 'app_card.dart';
import 'book_cover.dart';
import 'save_button.dart';

/// Horizontal card used on Home and Saved.
class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => Get.to(() => BookDetailsView(book: book)),
        child: Row(
          children: [
            BookCover(url: book.coverImage, width: 64, height: 96),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(book.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          size: 16, color: AppColors.rating),
                      const SizedBox(width: 4),
                      Text(book.rating.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SaveButton(book: book),
          ],
        ),
      ),
    );
  }
}
