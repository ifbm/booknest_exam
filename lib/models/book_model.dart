class BookModel {
  BookModel.fromJson(Map<String, dynamic> json)
      : id = _toInt(json['id']),
        title = json['title']?.toString() ?? 'Untitled',
        author = json['author']?.toString() ?? 'Unknown author',
        rating = double.tryParse('${json['rating']}') ?? 0,
        genre = json['genre']?.toString() ?? '',
        pageCount = _toInt(json['totalPages']),
        description = json['description']?.toString() ?? '',
        coverImage = json['coverImage']?.toString() ?? '';

  final int id;
  final String title;
  final String author;
  final double rating;
  final String genre;
  final int pageCount;
  final String description;
  final String coverImage;

  static int _toInt(Object? value) => int.tryParse('$value') ?? 0;
}
