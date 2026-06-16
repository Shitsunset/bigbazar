import 'package:bigbazar/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    group('email', () {
      test('should return null for valid email', () {
        expect(Validators.email('test@example.com'), null);
        expect(Validators.email('user.name@domain.co.uk'), null);
      });

      test('should return error message for invalid email', () {
        expect(Validators.email('invalid'), isNotNull);
        expect(Validators.email('test@'), isNotNull);
        expect(Validators.email('@example.com'), isNotNull);
        expect(Validators.email('test @example.com'), isNotNull);
      });

      test('should return error message for empty email', () {
        expect(Validators.email(''), isNotNull);
        expect(Validators.email(null), isNotNull);
      });
    });

    group('password', () {
      test('should return null for valid password', () {
        expect(Validators.password('password123'), null);
        expect(Validators.password('Test@123'), null);
      });

      test('should return error message for short password', () {
        expect(Validators.password('12345'), isNotNull);
      });

      test('should return error message for empty password', () {
        expect(Validators.password(''), isNotNull);
        expect(Validators.password(null), isNotNull);
      });
    });

    group('required', () {
      test('should return null for non-empty value', () {
        expect(Validators.required('test', 'Field'), null);
      });

      test('should return error message for empty value', () {
        expect(Validators.required('', 'Field'), isNotNull);
        expect(Validators.required(null, 'Field'), isNotNull);
      });
    });

    group('price', () {
      test('should return null for valid price', () {
        expect(Validators.price('100'), null);
        expect(Validators.price('99.99'), null);
        expect(Validators.price('0'), null);
      });

      test('should return error message for invalid price', () {
        expect(Validators.price('-10'), isNotNull);
        expect(Validators.price('abc'), isNotNull);
      });

      test('should return null for empty price', () {
        expect(Validators.price(''), null);
        expect(Validators.price(null), null);
      });
    });

    group('quantity', () {
      test('should return null for valid quantity', () {
        expect(Validators.quantity('1'), null);
        expect(Validators.quantity('100'), null);
      });

      test('should return error message for invalid quantity', () {
        expect(Validators.quantity('0'), isNotNull);
        expect(Validators.quantity('-1'), isNotNull);
        expect(Validators.quantity('abc'), isNotNull);
      });

      test('should return error message for empty quantity', () {
        expect(Validators.quantity(''), isNotNull);
        expect(Validators.quantity(null), isNotNull);
      });
    });
  });
}










