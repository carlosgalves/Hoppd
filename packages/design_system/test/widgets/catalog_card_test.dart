import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

void main() {
  setUpAll(loadHoppdFonts);

  testWidgets(
    "Cards leave out what a beer doesn't have, and show the bottle without a photo or when it fails to load",
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Super Bock Original'), findsOneWidget);
      expect(find.text('Super Bock Group'), findsOneWidget);
      expect(find.text('Pale Lager, 5.2%'), findsNothing);
      expect(find.text('Portugal'), findsNothing);
      expect(_bottleFinder(), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            image: MemoryImage(Uint8List.fromList([0, 1, 2])),
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_bottleFinder(), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            style: 'Pale Lager',
            abv: '5.2%',
            country: 'Portugal',
            countryCode: 'pt',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pale Lager, 5.2%'), findsOneWidget);
      expect(find.text('Portugal'), findsOneWidget);
    },
  );

  testWidgets('R-CAT-06: a beer card shows the display name', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBeerCard(
          name: 'Super Bock Original',
          brewery: 'Super Bock Group',
          onPressed: () {},
        ),
      ),
    );

    expect(find.text('Super Bock Original'), findsOneWidget);
    expect(find.text('Super Bock'), findsNothing);
  });

  testWidgets('R-CAT-07: a beer card shows the name as given, untranslated', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBeerCard(
          name: 'Amber Quay Pale',
          brewery: 'Harbour Lights Brewing',
          onPressed: () {},
        ),
      ),
    );

    expect(find.text('Amber Quay Pale'), findsOneWidget);
    expect(find.text('Amber Quay Pale Ale'), findsNothing);
  });

  testWidgets(
    'R-CAT-43: a beer card shows the style, or the family when there is no style',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            family: 'Pale Lager',
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('Pale Lager'), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            style: 'Pilsner',
            family: 'Pale Lager',
            onPressed: () {},
          ),
        ),
      );
      expect(find.text('Pilsner'), findsOneWidget);
      expect(find.text('Pale Lager'), findsNothing);
    },
  );

  testWidgets('The small beer card leaves out style, ABV and country', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBeerCard(
          name: 'Super Bock Original',
          brewery: 'Super Bock Group',
          style: 'Pale Lager',
          abv: '5.2%',
          country: 'Portugal',
          countryCode: 'pt',
          form: HoppdBeerCardForm.small,
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(HoppdBeerCard)).width, 160);
    expect(find.text('Pale Lager, 5.2%'), findsNothing);
    expect(find.text('Portugal'), findsNothing);
    expect(find.text('Super Bock Original'), findsOneWidget);
  });

  testWidgets(
    'The chosen card has a surface fill and a 2 px outline border, and can still show the focus ring',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            isChosen: true,
            onPressed: () {},
          ),
        ),
      );

      final surface = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(HoppdCardSurface),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = surface.decoration as BoxDecoration;
      expect(decoration.color, HoppdColors.light.surface);
      expect(decoration.border!.top.width, 2);
      expect(decoration.border!.top.color, HoppdColors.light.outline);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byType(HoppdFocusRing), findsOneWidget);
    },
  );

  testWidgets('A long name wraps and is never cut, on beer and brewery cards', (
    tester,
  ) async {
    const longName =
        '1906 La Pelirroja Galician Irish Red Ale With An Extra Long Name';
    await tester.pumpWidget(
      hoppdApp(
        size: const Size(320, 844),
        child: Column(
          children: [
            HoppdBeerCard(
              name: longName,
              brewery: 'Hijos de Rivera',
              onPressed: () {},
            ),
            HoppdBreweryCard(
              name: longName,
              country: 'Spain',
              beerCount: '12 beers',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );

    final beerName = tester.widget<Text>(find.text(longName).first);
    expect(beerName.overflow, isNot(TextOverflow.ellipsis));
    expect(beerName.maxLines, isNull);
    expect(find.text(longName), findsNWidgets(2));
  });

  testWidgets(
    'A whole card is one link: one tap area, one stop with Tab, and one item for a screen reader',
    (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Super Bock Original',
            brewery: 'Super Bock Group',
            country: 'Portugal',
            countryCode: 'pt',
            onPressed: () => opened++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Portugal'));
      expect(opened, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, 2);

      expect(
        tester.getSemantics(find.byType(HoppdBeerCard)).label,
        contains('Super Bock Original'),
      );
    },
  );

  testWidgets('A brewery without a logo shows its first letter', (
    tester,
  ) async {
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBreweryCard(
          name: 'Super Bock Group',
          country: 'Portugal',
          countryCode: 'pt',
          beerCount: '18 beers',
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('S'), findsOneWidget);
    expect(find.text('18 beers'), findsOneWidget);
  });

  testWidgets('NFR-05: a name with markup shows as plain text', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBeerCard(
          name: '<b>Super Bock</b>',
          brewery: 'Super Bock Group',
          onPressed: () {},
        ),
      ),
    );
    expect(find.text('<b>Super Bock</b>'), findsOneWidget);
  });

  testWidgets('The low beer card photo fills the card', (tester) async {
    await tester.pumpWidget(
      hoppdApp(
        child: HoppdBeerCard(
          name: 'A very long beer name that wraps onto another line',
          brewery: 'Super Bock Group',
          style: 'Pale Lager',
          abv: '5.2%',
          country: 'Portugal',
          countryCode: 'pt',
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byType(HoppdPhoto)).height,
      greaterThanOrEqualTo(112),
    );
    expect(
      tester.getSize(find.byType(HoppdPhoto)).height,
      closeTo(tester.getSize(find.byType(HoppdBeerCard)).height, 4),
    );
  });

  testWidgets('Cards fit at 320 px, with long names (NFR-31)', (tester) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      hoppdApp(
        size: const Size(320, 844),
        textScale: 2,
        child: HoppdBeerCard(
          name: 'Imperial Stout (Whiskey Oak) Extra Long',
          brewery: 'Burguesa',
          style: 'Imperial Stout',
          abv: '10%',
          country: 'Portugal',
          countryCode: 'pt',
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(HoppdBeerCard)).width,
      lessThanOrEqualTo(320),
    );

    await tester.pumpWidget(
      hoppdApp(
        size: const Size(320, 844),
        textScale: 2,
        child: HoppdBreweryCard(
          name: 'Super Bock Group',
          country: 'Portugal',
          countryCode: 'pt',
          beerCount: '18 beers',
          onPressed: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('Portugal')).width, greaterThan(40));
  });

  testWidgets(
    'A beer card shows Everyone, You if the User rated it, and nothing if nobody rated it',
    (tester) async {
      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Shared Saison',
            brewery: 'Hill Farmhouse',
            everyoneLabel: 'Everyone',
            everyoneText: '4.08',
            everyoneSemanticLabel: 'Everyone, 4.08',
            youLabel: 'You',
            youText: '3.67',
            youSemanticLabel: 'You, 3.67',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.text('4.08'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('3.67'), findsOneWidget);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Shared Saison',
            brewery: 'Hill Farmhouse',
            everyoneLabel: 'Everyone',
            everyoneText: '4.08',
            everyoneSemanticLabel: 'Everyone, 4.08',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsOneWidget);
      expect(find.text('You'), findsNothing);

      await tester.pumpWidget(
        hoppdApp(
          child: HoppdBeerCard(
            name: 'Harbour Lager',
            brewery: 'North Pier Brewing',
            onPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Everyone'), findsNothing);
      expect(find.text('You'), findsNothing);
      expect(find.text('4.08'), findsNothing);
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
