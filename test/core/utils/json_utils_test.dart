import 'package:flutter_basic/core/utils/json_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('readBool', () {
    test('reads common boolean values', () {
      expect(readBool(true), isTrue);
      expect(readBool(1), isTrue);
      expect(readBool('true'), isTrue);
      expect(readBool('1'), isTrue);
      expect(readBool(false), isFalse);
      expect(readBool(0), isFalse);
      expect(readBool('false'), isFalse);
    });

    test('uses the fallback for unknown values', () {
      expect(readBool(null), isFalse);
      expect(readBool('unknown', fallback: true), isTrue);
    });
  });

  test('readMap and readList return empty values for invalid input', () {
    expect(readMap('not a map'), isEmpty);
    expect(readList('not a list'), isEmpty);
  });

  test('readChildMapOrSelf reads a nested map or keeps the source', () {
    final source = <String, dynamic>{
      'name': 'top level',
      'user': {'name': 'nested'},
    };

    expect(readChildMapOrSelf(source, 'user')['name'], 'nested');
    expect(readChildMapOrSelf(source, 'missing')['name'], 'top level');
  });
}
