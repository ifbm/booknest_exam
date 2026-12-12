class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://booknest-exam-api.vercel.app/api';

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String books = '/books';
  static const String favorites = '/favorites';

  static String favorite(int bookId) => '$favorites/$bookId';
}
