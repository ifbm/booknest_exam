import 'package:get/get.dart';

import '../models/book_model.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

/// The one source of truth for saved books. Save icons, the Saved tab and the
/// profile count all read from here, so they stay in sync.
class FavoritesController extends GetxController {
  FavoritesController(this._api, {required this.onError});

  final ApiService _api;
  final void Function(String message) onError;

  final books = <BookModel>[].obs;
  final pendingIds = <int>{}.obs;
  final isLoading = false.obs;
  final hasLoaded = false.obs;
  final error = RxnString();

  /// Changes on logout, so late responses cannot leak into the next account.
  int _session = 0;
  int _changes = 0;

  bool isSaved(int id) => books.any((b) => b.id == id);

  Future<void> load() async {
    if (isLoading.value) return;
    final session = _session;
    isLoading.value = true;
    error.value = null;
    try {
      List<BookModel> result;
      int changes;
      do {
        // Fetch again if a book was saved or removed while we were waiting.
        changes = _changes;
        result = await _api.getFavorites();
        if (session != _session) return;
      } while (changes != _changes);
      books.assignAll(result);
      hasLoaded.value = true;
    } on ApiException catch (e) {
      if (session != _session) return;
      error.value = e.message;
    }
    isLoading.value = false;
  }

  Future<void> toggle(BookModel book) async {
    if (pendingIds.contains(book.id)) return;
    final session = _session;
    final removing = isSaved(book.id);
    pendingIds.add(book.id);
    try {
      try {
        if (removing) {
          await _api.removeFavorite(book.id);
        } else {
          await _api.addFavorite(book.id);
        }
      } on ApiException catch (e) {
        // 409: already saved. 404: already removed. Both are the wanted state.
        final alreadyDone = e.statusCode == (removing ? 404 : 409);
        if (!alreadyDone) rethrow;
      }
      if (session != _session) return;
      books.removeWhere((b) => b.id == book.id);
      if (!removing) books.add(book);
      _changes++;
    } on ApiException catch (e) {
      if (session == _session && !e.isUnauthorized) onError(e.message);
    } finally {
      if (session == _session) pendingIds.remove(book.id);
    }
  }

  void reset() {
    _session++;
    books.clear();
    pendingIds.clear();
    isLoading.value = false;
    hasLoaded.value = false;
    error.value = null;
  }
}
