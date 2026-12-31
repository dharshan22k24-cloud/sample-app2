import 'package:flutter_test/flutter_test.dart';

import 'package:grocery_genie/utils/validators.dart';

void main() {
  test('Validators reject invalid inputs and sanitize control characters', () {
    expect(Validators.requiredText('', label: 'Name'), 'Name is required');
    expect(Validators.requiredText('Apples', label: 'Name'), isNull);

    expect(Validators.email('bad-email'), isNotNull);
    expect(Validators.email('alex@grocerygenie.app'), isNull);

    expect(Validators.password('12345'), isNotNull);
    expect(Validators.password('abcdef'), isNotNull);
    expect(Validators.password('secret123'), isNull);

    expect(Validators.positiveQuantity('0'), isNotNull);
    expect(Validators.positiveQuantity('5'), isNull);

    expect(Validators.amount('-1'), isNotNull);
    expect(Validators.amount('12.50'), isNull);

    expect(Validators.sanitize('  Milk\n\t '), 'Milk');
  });
}
