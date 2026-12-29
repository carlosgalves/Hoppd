import 'package:data_remote/data_remote.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('R-BO-02: only a session whose app_metadata has the Admin role counts as an Admin', () {
    expect(isAdminRole({'role': 'admin'}), isTrue);
    expect(isAdminRole({'role': 'user'}), isFalse);
    expect(isAdminRole({}), isFalse);
    expect(isAdminRole({'role': 'Admin'}), isFalse);
  });
}
