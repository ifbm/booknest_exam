import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_endpoints.dart';
import '../models/book_model.dart';
import '../models/books_page_model.dart';
import '../models/user_model.dart';
import 'api_exception.dart';

/// The single HTTP layer of the app.
class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// The access token of the current session, held in memory.
  String? token;

  /// Called when the server rejects the current token.
  void Function()? onUnauthorized;

  Future<void> register(String name, String email, String password) async {
    await _send('POST', ApiEndpoints.register,
        auth: false,
        body: {'name': name, 'email': email, 'password': password});
  }

  Future<({String token, UserModel user})> login(
      String email, String password) async {
    final data = await _send('POST', ApiEndpoints.login,
        auth: false, body: {'email': email, 'password': password});
    return _parse(() => (
          token: data['accessToken'] as String,
          user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
        ));
  }

  Future<UserModel> me() async {
    final data = await _send('GET', ApiEndpoints.me);
    return _parse(
        () => UserModel.fromJson(data['user'] as Map<String, dynamic>));
  }

  Future<BooksPageModel> getBooks(
      {required int page, int limit = 10, String search = ''}) async {
    final data = await _send('GET', ApiEndpoints.books, query: {
      'page': '$page',
      'limit': '$limit',
      if (search.isNotEmpty) 'search': search,
    });
    return _parse(() => BooksPageModel.fromJson(data));
  }

  Future<List<BookModel>> getFavorites() async {
    final data = await _send('GET', ApiEndpoints.favorites);
    return _parse(() => BooksPageModel.fromJson(data).books);
  }

  Future<void> addFavorite(int bookId) async {
    await _send('POST', ApiEndpoints.favorites, body: {'bookId': bookId});
  }

  Future<void> removeFavorite(int bookId) async {
    await _send('DELETE', ApiEndpoints.favorite(bookId));
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool auth = true,
  }) async {
    final sentToken = auth ? token : null;
    final uri = Uri.parse('${ApiEndpoints.baseUrl}$path')
        .replace(queryParameters: query);
    final request = http.Request(method, uri);
    request.headers['Content-Type'] = 'application/json';
    if (sentToken != null) {
      request.headers['Authorization'] = 'Bearer $sentToken';
    }
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request))
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const ApiException('The server took too long to respond.');
    } catch (_) {
      throw const ApiException(
          'Check your connection and try again.');
    }

    Map<String, dynamic> json = {};
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (_) {
      // Not JSON, for example a gateway error page. Handled below.
    }

    final status = response.statusCode;
    if (status < 200 || status >= 300 || json['success'] == false) {
      // Ignore late replies that belong to an older session.
      if (status == 401 && sentToken != null && sentToken == token) {
        onUnauthorized?.call();
      }
      throw ApiException(
        json['message']?.toString() ?? 'Something went wrong ($status).',
        statusCode: status,
      );
    }
    final data = json['data'];
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  T _parse<T>(T Function() read) {
    try {
      return read();
    } catch (_) {
      throw const ApiException('Unexpected response from the server.',
          statusCode: 500);
    }
  }
}
