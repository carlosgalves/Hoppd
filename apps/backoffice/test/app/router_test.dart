import 'package:backoffice/app/router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('R-BO-01: localhost, 127.0.0.1 and ::1 are this computer', () {
    expect(isBackofficeHost(Uri.parse('http://localhost:8080/')), isTrue);
    expect(isBackofficeHost(Uri.parse('http://127.0.0.1:8080/')), isTrue);
    expect(isBackofficeHost(Uri.parse('http://[::1]:8080/')), isTrue);
    expect(isBackofficeHost(Uri.parse('http://backoffice.example/')), isFalse);
  });
}
