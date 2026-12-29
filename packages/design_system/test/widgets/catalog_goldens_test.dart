@Tags(['golden'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../theme/theme_helper.dart';

final Uint8List _png = File('test/widgets/photo.png').readAsBytesSync();

void main() {
  setUpAll(loadHoppdFonts);

  for (final brightness in Brightness.values) {
    final theme = brightness == Brightness.dark ? 'dark' : 'light';

    testWidgets('Each Catalog widget in $theme', (tester) async {
      tester.view.physicalSize = const Size(390, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final photo = MemoryImage(_png);

      await tester.pumpWidget(
        hoppdApp(
          brightness: brightness,
          size: const Size(390, 2800),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HoppdBeerCard(
                  name: 'Super Bock Original',
                  brewery: 'Super Bock Group',
                  style: 'Pale Lager',
                  abv: '5.2%',
                  country: 'Portugal',
                  countryCode: 'pt',
                  onPressed: () {},
                ),
                const SizedBox(height: 16),
                HoppdBeerCard(
                  name: 'Super Bock Original',
                  brewery: 'Super Bock Group',
                  style: 'Pale Lager',
                  abv: '5.2%',
                  country: 'Portugal',
                  countryCode: 'pt',
                  isChosen: true,
                  onPressed: () {},
                ),
                const SizedBox(height: 16),
                HoppdBeerCard(
                  name: 'A very long beer name that wraps onto another line',
                  brewery: 'Super Bock Group',
                  style: 'Pale Lager',
                  abv: '5.2%',
                  country: 'Portugal',
                  countryCode: 'pt',
                  form: HoppdBeerCardForm.tall,
                  image: photo,
                  onPressed: () {},
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: HoppdBeerCard(
                    name: 'Super Bock Original',
                    brewery: 'Super Bock Group',
                    form: HoppdBeerCardForm.small,
                    onPressed: () {},
                  ),
                ),
                const SizedBox(height: 16),
                HoppdBreweryCard(
                  name: 'Super Bock Group',
                  country: 'Portugal',
                  countryCode: 'pt',
                  beerCount: '12 beers',
                  onPressed: () {},
                ),
                const SizedBox(height: 16),
                HoppdBreweryCard(
                  name: 'A very long brewery name that wraps onto another line',
                  country: 'Portugal',
                  countryCode: 'pt',
                  beerCount: '3 beers',
                  image: photo,
                  onPressed: () {},
                ),
                const SizedBox(height: 16),
                const SizedBox(height: 120, child: HoppdPhoto()),
                const SizedBox(height: 16),
                HoppdBreweryLogo(image: photo),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    HoppdFlag(countryCode: 'pt'),
                    SizedBox(width: 8),
                    HoppdFlag(countryCode: 'zz'),
                  ],
                ),
                const SizedBox(height: 16),
                HoppdSearchField(
                  label: 'Search',
                  clearLabel: 'Clear search',
                  controller: TextEditingController(text: 'Super Bock'),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    HoppdSmallButton(
                      label: 'Filters',
                      icon: Icons.tune,
                      onPressed: () {},
                    ),
                    HoppdIconButton(
                      icon: Icons.grid_view,
                      label: 'Show as grid',
                      onPressed: () {},
                    ),
                    HoppdChoice(
                      label: 'Stout',
                      isChosen: true,
                      onPressed: () {},
                    ),
                    HoppdChoice(
                      label: 'Portugal',
                      isInUse: true,
                      onPressed: () {},
                    ),
                    const HoppdTag(label: 'Crisp (1)'),
                  ],
                ),
                const SizedBox(height: 16),
                HoppdChoiceField(
                  label: 'Country',
                  value: 'Portugal',
                  countryCode: 'pt',
                  onPressed: () {},
                ),
                const SizedBox(height: 16),
                HoppdRangeSlider(
                  min: 0,
                  max: 15,
                  step: 0.5,
                  from: 5,
                  to: 15,
                  fromLabel: 'From',
                  toLabel: 'To',
                  fieldMax: 100,
                  unboundedMaxLabel: '15%+',
                  format: (value) => '${value.toStringAsFixed(1)}%',
                  onChanged: ({required from, required to}) {},
                ),
                const SizedBox(height: 16),
                const HoppdFact(name: 'ABV', value: '5.2%'),
                const SizedBox(height: 16),
                const HoppdFact(
                  name: 'Country',
                  value: 'Portugal',
                  leading: HoppdFlag(countryCode: 'pt'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/catalog_$theme.png'),
      );
    });
  }
}
