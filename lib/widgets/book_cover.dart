import 'package:flutter/material.dart';

import '../constants/app_assets.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    this.radius = 8,
  });

  final String url;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        // Lets covers show on web even without CORS headers.
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _placeholder(),
        errorBuilder: (context, error, stack) => _placeholder(),
      ),
    );
  }

  Widget _placeholder() => Image.asset(AppAssets.coverPlaceholder,
      width: width, height: height, fit: BoxFit.cover);
}
