import 'package:flutter_test/flutter_test.dart';
import 'package:friend_of_the_earth/utils/validators.dart';

void main() {
  group('Validators Tests', () {
    test('Email validator', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('invalid'), 'Please enter a valid email');
      expect(Validators.email('test@example.com'), null);
    });

    test('Password validator', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password('short'), 'Password must be at least 8 characters');
      expect(Validators.password('password'), 'Password must contain at least one letter and one number');
      expect(Validators.password('password123'), null);
    });

    test('Name validator', () {
      expect(Validators.name(null), 'Name is required');
      expect(Validators.name('a'), 'Name must be at least 2 characters');
      expect(Validators.name('John'), null);
    });
  });
}
