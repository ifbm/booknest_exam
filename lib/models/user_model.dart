class UserModel {
  const UserModel({required this.name, required this.email});

  UserModel.fromJson(Map<String, dynamic> json)
      : name = json['name']?.toString() ?? '',
        email = json['email']?.toString() ?? '';

  final String name;
  final String email;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return '$first$last'.toUpperCase();
  }
}
