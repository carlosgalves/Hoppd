import 'dart:io';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

final Uint8List _png = File('test/widgets/photo.png').readAsBytesSync();

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    "Without a photo, or if it can't be loaded, a beer shows the bottle. A photo is shown whole, never cropped.",
    (tester) async {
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
      final photo = tester.widget<Image>(
        find.descendant(
          of: find.byType(HoppdPhoto),
          matching: find.byType(Image),
        ),
      );
      expect(photo.fit, BoxFit.contain);
      expect(photo.image, isA<MemoryImage>());

      await tester.pumpWidget(
        hoppdApp(
          child: const SizedBox(width: 80, height: 120, child: HoppdPhoto()),
        ),
      );
      await tester.pumpAndSettle();
      expect(_bottleFinder(), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: SizedBox(
            width: 80,
            height: 120,
            child: HoppdPhoto(
              image: MemoryImage(Uint8List.fromList([0, 1, 2])),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_bottleFinder(), findsOneWidget);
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

    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBreweryLogo(
          image: MemoryImage(Uint8List.fromList([0, 1, 2])),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(HoppdBreweryLogo)), Size.zero);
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
      await tester.pump();
      expect(_flagAsset(tester), contains('xx.svg'));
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
