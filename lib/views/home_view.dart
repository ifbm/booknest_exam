import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';
import '../controllers/books_controller.dart';
import '../controllers/home_controller.dart';
import '../controllers/session_controller.dart';
import '../widgets/book_card.dart';
import '../widgets/state_message.dart';
import 'profile_view.dart';
import 'saved_view.dart';

/// Holds the Home, Saved and Profile tabs.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final home = Get.find<HomeController>();
    return Obx(() => Scaffold(
          body: SafeArea(
            child: IndexedStack(
              index: home.tabIndex.value,
              children: const [_CatalogTab(), SavedView(), ProfileView()],
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: home.tabIndex.value,
            onDestinationSelected: (i) {
              FocusManager.instance.primaryFocus?.unfocus();
              home.tabIndex.value = i;
            },
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.home_outlined), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.bookmark_border),
                  selectedIcon: Icon(Icons.bookmark),
                  label: 'Saved'),
              NavigationDestination(
                  icon: Icon(Icons.person_outline), label: 'Profile'),
            ],
          ),
        ));
  }
}

class _CatalogTab extends StatelessWidget {
  const _CatalogTab();

  @override
  Widget build(BuildContext context) {
    final catalog = Get.find<BooksController>();
    final session = Get.find<SessionController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() => Text('Hello, ${session.user.value?.name ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold))),
              const SizedBox(height: 4),
              const Text('What will you read today?',
                  style: TextStyle(
                      fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              TextField(
                controller: catalog.searchText,
                onChanged: catalog.onSearchChanged,
                textInputAction: TextInputAction.search,
                style: const TextStyle(fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search by title or author',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: catalog.searchText,
                    builder: (context, value, _) => value.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: catalog.clearSearch,
                            icon: const Icon(Icons.close, size: 20),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Discover Books',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        Expanded(child: Obx(() => _results(catalog))),
      ],
    );
  }

  Widget _results(BooksController catalog) {
    if (catalog.isLoading.value) {
      return const StateMessage(
        title: 'Loading books...',
        message: 'Fetching the BookNest catalogue',
      );
    }
    final error = catalog.error.value;
    if (error != null) {
      return StateMessage(
        icon: Icons.error_outline,
        isError: true,
        title: "Couldn't load books",
        message: error,
        onRetry: catalog.loadFirstPage,
      );
    }
    if (catalog.books.isEmpty) {
      return StateMessage(
        icon: Icons.search,
        title: 'No books found',
        message: catalog.query.value.isEmpty
            ? 'The catalogue is empty right now.'
            : 'No title or author matches "${catalog.query.value}". '
                'Try another search.',
      );
    }

    final loadingMore = catalog.isLoadingMore.value;
    final moreError = catalog.loadMoreError.value;
    final hasFooter = loadingMore || moreError != null;
    final count = catalog.books.length;

    // Metrics notifications also cover tall screens where page 1 does not
    // fill the list, so the user would never be able to scroll.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        catalog.onScroll(n.metrics.extentAfter);
        return false;
      },
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) {
          catalog.onScroll(n.metrics.extentAfter);
          return false;
        },
        child: ListView.builder(
          // A new query starts again from the top.
          key: ValueKey(catalog.query.value),
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          itemCount: count + (hasFooter ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < count) return BookCard(book: catalog.books[index]);
            return _footer(catalog, loadingMore);
          },
        ),
      ),
    );
  }

  Widget _footer(BooksController catalog, bool loading) {
    const style = TextStyle(fontSize: 13, color: AppColors.textSecondary);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: loading
            ? const [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 8),
                Text('Loading more books...', style: style),
              ]
            : [
                const Flexible(
                    child: Text("Couldn't load more books.", style: style)),
                TextButton(
                  onPressed: catalog.loadNextPage,
                  child: const Text('Retry'),
                ),
              ],
      ),
    );
  }
}
