import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

/// An 8×16 PNG, used as a stand-in photo.
final _png = Uint8List.fromList(const [
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  8,
  0,
  0,
  0,
  16,
  8,
  6,
  0,
  0,
  0,
  43,
  138,
  62,
  125,
  0,
  0,
  0,
  24,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  60,
  161,
  161,
  241,
  159,
  1,
  15,
  96,
  194,
  39,
  57,
  170,
  96,
  184,
  41,
  0,
  0,
  109,
  48,
  2,
  55,
  132,
  206,
  121,
  183,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
]);

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    "Without a photo, or if it can't be loaded, a beer shows the bottle. A photo is shown whole, never cropped.",
    (tester) async {
      await tester.pumpWidget(hoppdApp(child: const HoppdPhoto()));
      await tester.pumpAndSettle();
      expect(_bottleFinder(), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdPhoto(image: MemoryImage(Uint8List.fromList([0, 1, 2]))),
        ),
      );
      await tester.pumpAndSettle();
      expect(_bottleFinder(), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: SizedBox(
            width: 80,
            height: 120,
            child: HoppdPhoto(image: MemoryImage(_png)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_bottleFinder(), findsNothing);
      final photo = tester.widget<Image>(find.byType(Image));
      expect(photo.fit, BoxFit.contain);
      expect(photo.image, isA<MemoryImage>());
    },
  );

  testWidgets('A brewery without a logo shows nothing in the logo widget', (
    tester,
  ) async {
    await tester.pumpWidget(hoppdApp(child: const HoppdBreweryLogo()));
    expect(find.byType(HoppdBreweryLogo), findsOneWidget);
    expect(tester.getSize(find.byType(HoppdBreweryLogo)), Size.zero);

    await tester.pumpWidget(
      hoppdApp(child: HoppdBreweryLogo(image: MemoryImage(_png))),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(HoppdBreweryLogo)), const Size(96, 96));
  });

  testWidgets(
    'An unknown country code shows the question mark. Screen readers skip the flag.',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(child: const HoppdFlag(countryCode: 'pt')),
      );
      await tester.pumpAndSettle();
      expect(_flagAsset(tester), contains('pt.svg'));

      await tester.pumpWidget(
        hoppdApp(child: const HoppdFlag(countryCode: 'zz')),
      );
      await tester.pumpAndSettle();
      expect(_flagAsset(tester), contains('xx.svg'));

      final semantics = tester.getSemantics(find.byType(HoppdFlag));
      expect(semantics.label, isEmpty);
    },
  );
}

Finder _bottleFinder() {
  return find.byWidgetPredicate((widget) {
    return widget is Image &&
        widget.image is AssetImage &&
        (widget.image as AssetImage).assetName.contains('placeholder_beer');
  });
}

String _flagAsset(WidgetTester tester) {
  final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
  final loader = svg.bytesLoader;
  return loader.toString();
}
