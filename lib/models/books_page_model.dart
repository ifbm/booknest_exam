import 'book_model.dart';

class BooksPageModel {
  BooksPageModel.fromJson(Map<String, dynamic> json)
      : books = (json['books'] as List<dynamic>? ?? [])
            .map((e) => BookModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        hasNextPage =
            (json['pagination'] as Map<String, dynamic>?)?['hasNextPage'] ==
                true;

  final List<BookModel> books;
  final bool hasNextPage;
}
