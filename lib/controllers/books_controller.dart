import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../models/book_model.dart';
import '../services/api_exception.dart';
import '../services/api_service.dart';

/// Catalog, search and pagination.
class BooksController extends GetxController {
  BooksController(this._api);

  final ApiService _api;

  final searchText = TextEditingController();
  final books = <BookModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final error = RxnString();
  final loadMoreError = RxnString();
  final query = ''.obs;

  Timer? _debounce;
  int _page = 0;
  bool _hasNextPage = false;

  /// Every new search gets a new id, so older responses are ignored.
  int _requestId = 0;

  void onSearchChanged(String value) {
    _debounce?.cancel();
    final next = value.trim();
    if (next == query.value) return;
    _debounce = Timer(const Duration(milliseconds: 500), () {
      query.value = next;
      loadFirstPage();
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    searchText.clear();
    query.value = '';
    loadFirstPage();
  }

  Future<void> loadFirstPage() async {
    final id = ++_requestId;
    books.clear();
    _page = 0;
    _hasNextPage = false;
    error.value = null;
    loadMoreError.value = null;
    isLoadingMore.value = false;
    isLoading.value = true;
    try {
      final result = await _api.getBooks(page: 1, search: query.value);
      if (id != _requestId) return;
      books.assignAll(result.books);
      _page = 1;
      _hasNextPage = result.hasNextPage;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      error.value = e.message;
    }
    isLoading.value = false;
  }

  /// Called by the list as it scrolls.
  void onScroll(double extentAfter) {
    if (extentAfter < 100 && loadMoreError.value == null) loadNextPage();
  }

  Future<void> loadNextPage() async {
    if (isLoading.value || isLoadingMore.value || !_hasNextPage) return;
    final id = _requestId;
    loadMoreError.value = null;
    isLoadingMore.value = true;
    try {
      final result = await _api.getBooks(page: _page + 1, search: query.value);
      if (id != _requestId) return;
      books.addAll(result.books);
      _page++;
      _hasNextPage = result.hasNextPage;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      loadMoreError.value = e.message;
    }
    isLoadingMore.value = false;
  }

  void reset() {
    _debounce?.cancel();
    _requestId++;
    _page = 0;
    _hasNextPage = false;
    searchText.clear();
    query.value = '';
    books.clear();
    error.value = null;
    loadMoreError.value = null;
    isLoading.value = false;
    isLoadingMore.value = false;
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchText.dispose();
    super.onClose();
  }
}
