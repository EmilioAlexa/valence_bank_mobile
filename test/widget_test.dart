import 'package:flutter_test/flutter_test.dart';
import 'package:valence_mobile/core/utils/validators.dart';

void main() {
  test('validates transaction PINs', () {
    expect(Validators.pin('123'), isNotNull);
    expect(Validators.pin('12a4'), isNotNull);
    expect(Validators.pin('1234'), isNull);
  });
}
