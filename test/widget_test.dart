import 'package:booknest_exam/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('profile initials come from the first and last name', () {
    const user = UserModel(name: 'ali raza khan', email: 'a@example.com');
    expect(user.initials, 'AK');
  });
}
