import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('The bundled bottle is at most 800 px and 150 KB', () async {
    final data = await rootBundle.load('assets/placeholder_beer.webp');
    expect(data.lengthInBytes, lessThanOrEqualTo(150 * 1024));

    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    final image = frame.image;
    addTearDown(image.dispose);
    expect(image.width, lessThanOrEqualTo(800));
    expect(image.height, lessThanOrEqualTo(800));
  });

  test('Country flags and their licence are bundled', () async {
    final licence = await rootBundle.loadString('assets/flags/LICENSE.md');
    expect(licence, contains('MIT License'));
    expect(licence, contains('HatScripts'));

    final portugal = await rootBundle.loadString('assets/flags/country/pt.svg');
    expect(portugal, contains('<svg'));
    final unknown = await rootBundle.loadString('assets/flags/country/xx.svg');
    expect(unknown, contains('<svg'));

    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    expect(assets, contains('assets/flags/country/pt.svg'));
    expect(
      assets.where((asset) => asset.contains('assets/flags/language/')),
      isEmpty,
    );
  });
}
