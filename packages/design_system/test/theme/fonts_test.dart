import 'package:design_system/design_system.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'No font is requested from Google for English or Portuguese text',
    () async {
      final manifest = await rootBundle.loadString('FontManifest.json');
      expect(manifest, contains('Figtree'));
      expect(manifest, contains('Sansita'));
      expect(manifest, isNot(contains('fonts.gstatic.com')));

      final typography = HoppdTypography.from(HoppdColors.light.text);
      expect(
        typography.body.fontFamily,
        'packages/${HoppdTypography.package}/${HoppdTypography.figtreeFamily}',
      );
      expect(
        typography.screenTitle.fontFamily,
        'packages/${HoppdTypography.package}/${HoppdTypography.sansitaFamily}',
      );
    },
  );
}
