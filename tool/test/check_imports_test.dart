import 'dart:io';

import 'package:test/test.dart';

import '../check_imports.dart';

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('check_imports_');
  });

  tearDown(() {
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  test('NFR-32: domain importing Flutter is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:flutter/material.dart';\n",
    );

    expect(_uris(root), contains('package:flutter/material.dart'));
  });

  test('NFR-32: domain importing Supabase is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:supabase/supabase.dart';\n",
    );

    expect(_uris(root), contains('package:supabase/supabase.dart'));
  });

  test('NFR-32: domain importing drift is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:drift/drift.dart';\n",
    );

    expect(_uris(root), contains('package:drift/drift.dart'));
  });

  test('NFR-32: domain importing JSON code is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'dart:convert';\n"
          "import 'package:json_annotation/json_annotation.dart';\n",
    );

    expect(
      _uris(root),
      containsAll([
        'dart:convert',
        'package:json_annotation/json_annotation.dart',
      ]),
    );
  });

  test("NFR-32: a capability may not import another capability's files", () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import '../ratings/rating.dart';\n",
    );
    _write(
      root,
      'packages/domain/lib/src/ratings/rating.dart',
      'class Rating {}\n',
    );

    expect(_uris(root), contains('../ratings/rating.dart'));
  });

  test("NFR-32: a capability may import another's public contract", () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:domain/ratings.dart';\n",
    );
    _write(
      root,
      'packages/domain/lib/ratings.dart',
      "export 'src/ratings/rating.dart';\n",
    );

    expect(findForbiddenImports(root), isEmpty);
  });

  test('NFR-32: only dependencies_android.dart may import data_local', () {
    _write(
      root,
      'apps/hoppd/lib/main_web.dart',
      "import 'package:data_local/data_local.dart';\n",
    );

    expect(_uris(root), contains('package:data_local/data_local.dart'));
  });

  test('NFR-32: dependencies_android.dart may import data_local', () {
    _write(
      root,
      'apps/hoppd/lib/app/dependencies_android.dart',
      "import 'package:data_local/data_local.dart';\n",
    );

    expect(findForbiddenImports(root), isEmpty);
  });

  test('NFR-32: a screen may not import the Data layer', () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart',
      "import 'package:data_remote/data_remote.dart';\n",
    );

    expect(_uris(root), contains('package:data_remote/data_remote.dart'));
  });

  test('NFR-32: a Bloc may not import another Bloc', () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/rate_beer_bloc.dart',
      "import '../catalog/find_beers_bloc.dart';\n",
    );
    _write(
      root,
      'apps/hoppd/lib/presentation/catalog/find_beers_bloc.dart',
      'class FindBeersBloc {}\n',
    );

    expect(_uris(root), contains('../catalog/find_beers_bloc.dart'));
  });

  test('NFR-32: a Bloc may not import Flutter', () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/rate_beer_bloc.dart',
      "import 'package:flutter/material.dart';\n",
    );

    expect(_uris(root), contains('package:flutter/material.dart'));
  });

  test(
    'NFR-32: a screen may import its Bloc, Domain types and design_system',
    () {
      _write(
        root,
        'apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart',
        "import 'package:design_system/design_system.dart';\n"
            "import 'package:domain/ratings.dart';\n"
            "import 'rate_beer_bloc.dart';\n",
      );
      _write(
        root,
        'apps/hoppd/lib/presentation/ratings/rate_beer_bloc.dart',
        "import 'package:domain/ratings.dart';\n",
      );

      expect(findForbiddenImports(root), isEmpty);
    },
  );

  test("NFR-32: another package may not import a package's src files", () {
    _write(
      root,
      'packages/data/remote/lib/src/catalog/remote_beer_repository.dart',
      "import 'package:domain/src/catalog/beer.dart';\n",
    );

    expect(_uris(root), contains('package:domain/src/catalog/beer.dart'));
  });

  test('NFR-32: data_local may import its own files', () {
    _write(
      root,
      'packages/data/local/lib/data_local.dart',
      "export 'src/database.dart';\n",
    );
    _write(
      root,
      'packages/data/local/test/data_local_test.dart',
      "import 'package:data_local/data_local.dart';\n",
    );

    expect(findForbiddenImports(root), isEmpty);
  });

  test('NFR-32: a conditional import of data_local is forbidden', () {
    _write(
      root,
      'apps/hoppd/lib/app/dependencies.dart',
      "import 'dependencies_stub.dart'\n"
          "    if (dart.library.io) 'package:data_local/data_local.dart';\n",
    );

    expect(_uris(root), ['package:data_local/data_local.dart']);
  });

  test("NFR-32: a screen may not import another capability's screen", () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart',
      "import '../catalog/find_screen.dart';\n",
    );

    expect(_uris(root), contains('../catalog/find_screen.dart'));
  });

  test("NFR-32: an adapter may not import another capability's adapter", () {
    _write(
      root,
      'packages/data/remote/lib/src/ratings/remote_rating_repository.dart',
      "import '../catalog/beer_dto.dart';\n",
    );

    expect(_uris(root), contains('../catalog/beer_dto.dart'));
  });

  for (final uri in [
    'package:flutter_bloc/flutter_bloc.dart',
    'package:postgrest/postgrest.dart',
    'package:drift_flutter/drift_flutter.dart',
  ]) {
    test('NFR-32: domain importing $uri is forbidden', () {
      _write(
        root,
        'packages/domain/lib/src/catalog/beer.dart',
        "import '$uri';\n",
      );

      expect(_uris(root), contains(uri));
    });
  }

  test("NFR-32: folders that aren't Hoppd's are left out", () {
    _write(
      root,
      'RE-Skills/lib/a.dart',
      "import 'package:other/src/b.dart';\n",
    );

    expect(findForbiddenImports(root), isEmpty);
  });

  test("NFR-32: another package's files may not be imported by path", () {
    _write(
      root,
      'apps/hoppd/lib/app/router.dart',
      "import '../../../../packages/domain/lib/src/catalog/beer.dart';\n",
    );

    expect(_uris(root), [
      '../../../../packages/domain/lib/src/catalog/beer.dart',
    ]);
  });

  test('NFR-32: a widget of a screen may not import the Data layer', () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/widgets/stars.dart',
      "import 'package:data_remote/data_remote.dart';\n",
    );

    expect(_uris(root), ['package:data_remote/data_remote.dart']);
  });

  test('NFR-32: domain importing design_system is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:design_system/design_system.dart';\n",
    );

    expect(_uris(root), ['package:design_system/design_system.dart']);
  });

  test('NFR-32: domain importing an app is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:hoppd/app/app.dart';\n",
    );

    expect(_uris(root), ['package:hoppd/app/app.dart']);
  });

  test('NFR-32: a repository in a folder named build is read', () {
    final nested = Directory('${root.path}/build/Hoppd');
    _write(
      nested,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'dart:ui';\n",
    );

    expect(_uris(nested), ['dart:ui']);
  });

  test('NFR-32: a screen may not import Supabase', () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart',
      "import 'package:supabase_flutter/supabase_flutter.dart';\n",
    );

    expect(_uris(root), ['package:supabase_flutter/supabase_flutter.dart']);
  });

  test('NFR-32: a screen may not import drift', () {
    _write(
      root,
      'apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart',
      "import 'package:drift/drift.dart';\n",
    );

    expect(_uris(root), ['package:drift/drift.dart']);
  });

  test('NFR-32: design_system may not import the Data layer', () {
    _write(
      root,
      'packages/design_system/lib/src/widgets/hoppd_button.dart',
      "import 'package:data_remote/data_remote.dart';\n",
    );

    expect(_uris(root), ['package:data_remote/data_remote.dart']);
  });

  test('NFR-32: the Data layer may not import design_system', () {
    _write(
      root,
      'packages/data/remote/lib/src/ratings/remote_rating_repository.dart',
      "import 'package:design_system/design_system.dart';\n",
    );

    expect(_uris(root), ['package:design_system/design_system.dart']);
  });

  test('NFR-32: the Data layer may not import an app', () {
    _write(
      root,
      'packages/data/remote/lib/src/ratings/remote_rating_repository.dart',
      "import 'package:hoppd/presentation/ratings/rate_beer_screen.dart';\n",
    );

    expect(_uris(root), [
      'package:hoppd/presentation/ratings/rate_beer_screen.dart',
    ]);
  });

  test('NFR-32: the Data layer may not import Bloc', () {
    _write(
      root,
      'packages/data/remote/lib/src/ratings/remote_rating_repository.dart',
      "import 'package:flutter_bloc/flutter_bloc.dart';\n",
    );

    expect(_uris(root), ['package:flutter_bloc/flutter_bloc.dart']);
  });

  test("NFR-32: the Domain's tests may not import the Data layer", () {
    _write(
      root,
      'packages/domain/test/catalog/beer_test.dart',
      "import 'package:data_remote/data_remote.dart';\n",
    );

    expect(_uris(root), ['package:data_remote/data_remote.dart']);
  });

  test('NFR-32: domain importing test_support is forbidden', () {
    _write(
      root,
      'packages/domain/lib/src/catalog/beer.dart',
      "import 'package:test_support/test_support.dart';\n",
    );

    expect(_uris(root), ['package:test_support/test_support.dart']);
  });

  test(
    'NFR-32: each layer may import the Domain, and an app connects them',
    () {
      for (final path in [
        'apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart',
        'packages/data/remote/lib/src/ratings/remote_rating_repository.dart',
      ]) {
        _write(root, path, "import 'package:domain/ratings.dart';\n");
      }
      _write(
        root,
        'apps/hoppd/lib/app/dependencies_web.dart',
        "import 'package:data_remote/data_remote.dart';\n",
      );
      _write(
        root,
        'packages/domain/test/catalog/beer_test.dart',
        "import 'package:test_support/test_support.dart';\n",
      );

      expect(findForbiddenImports(root), isEmpty);
    },
  );
}

List<String> _uris(Directory root) {
  return [for (final finding in findForbiddenImports(root)) finding.importUri];
}

void _write(Directory root, String relativePath, String contents) {
  final file = File('${root.path}/$relativePath');
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(contents);
}
