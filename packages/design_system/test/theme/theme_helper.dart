import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> loadHoppdFonts() async {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> load(String family, List<String> assets) async {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }

  const figTree = [
    'fonts/Figtree-Regular.ttf',
    'fonts/Figtree-Medium.ttf',
    'fonts/Figtree-SemiBold.ttf',
  ];
  const sansita = ['fonts/Sansita-Bold.ttf', 'fonts/Sansita-ExtraBold.ttf'];

  // Package tests register the family as Figtree; apps use the package prefix.
  await load('Figtree', figTree);
  await load('Sansita', sansita);
  await load('packages/design_system/Figtree', figTree);
  await load('packages/design_system/Sansita', sansita);
  await load('MaterialIcons', ['fonts/MaterialIcons-Regular.otf']);
}

Widget hoppdApp({
  required Widget child,
  Brightness brightness = Brightness.light,
  Size size = const Size(390, 844),
  double textScale = 1,
}) {
  return MaterialApp(
    theme: HoppdTheme.light(),
    darkTheme: HoppdTheme.dark(),
    themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Padding(padding: const EdgeInsets.all(24), child: child),
      ),
    ),
  );
}
