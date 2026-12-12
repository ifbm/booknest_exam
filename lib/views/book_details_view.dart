import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/book_model.dart';
import '../widgets/app_card.dart';
import '../widgets/book_cover.dart';
import '../widgets/round_back_button.dart';
import '../widgets/save_button.dart';

class BookDetailsView extends StatelessWidget {
  const BookDetailsView({super.key, required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                      alignment: Alignment.centerLeft,
                      child: RoundBackButton()),
                  Text('Book Details',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                        child: BookCover(
                            url: book.coverImage,
                            width: 160,
                            height: 236,
                            radius: 12)),
                    const SizedBox(height: 16),
                    Center(
                      child: Text(book.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: Text(book.author,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary)),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Row(
                        children: [
                          _stat('Rating', book.rating.toStringAsFixed(1),
                              star: true),
                          _stat('Genre', book.genre),
                          _stat('Pages', '${book.pageCount}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text('Description',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(book.description,
                        style: const TextStyle(
                            height: 1.6, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SaveButton(book: book, expanded: true),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value, {bool star = false}) => Expanded(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (star)
                  const Icon(Icons.star, size: 16, color: AppColors.rating),
                if (star) const SizedBox(width: 4),
                Flexible(
                  child: Text(value,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      );
}
