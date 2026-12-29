import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/catalog.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/new_reference.dart';
import 'package:hoppd/app/router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/start/missing_settings_screen.dart';
import 'package:hoppd/presentation/start/unexpected_error_screen.dart';

/// MaterialApp, theme, language, and the screens for when Hoppd can't start.
class HoppdApp extends StatefulWidget {
  const new({
    required this.settings,
    this.router,
    this.onTryAgain,
    this.newReference,
    this.startFailed = false,
    this.accounts,
    this.catalog,
    this.catalogViews,
    this.ratings,
    this.canAdd,
    this.canScan,
    super.key,
  });

  final ConfigRead settings;
  final GoRouter? router;
  final VoidCallback? onTryAgain;
  final String Function()? newReference;
  final bool startFailed;
  final AccountRepository? accounts;
  final CatalogRepository? catalog;
  final CatalogViewStore? catalogViews;
  final RatingRepository? ratings;
  final bool? canAdd;
  final bool? canScan;

  @override
  State<HoppdApp> createState() => _HoppdAppState();
}

class _HoppdAppState extends State<HoppdApp> {
  late GoRouter _router;
  late bool _ownsRouter;
  FlutterExceptionHandler? _previousOnError;
  String? _unexpectedReference;

  @override
  void initState() {
    super.initState();
    _ownsRouter = widget.router == null;
    _router =
        widget.router ??
        createRouter(canAdd: widget.canAdd ?? false, canScan: widget.canScan);
    _previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      _previousOnError?.call(details);
      _showUnexpected();
    };
    if (widget.startFailed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showUnexpected());
    }
  }

  @override
  void didUpdateWidget(HoppdApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.router;
    if (next != null && next != _router) {
      if (_ownsRouter) {
        _router.dispose();
      }
      _ownsRouter = false;
      _router = next;
    }
  }

  @override
  void dispose() {
    FlutterError.onError = _previousOnError;
    if (_ownsRouter) {
      _router.dispose();
    }
    super.dispose();
  }

  void _showUnexpected() {
    if (!mounted || _unexpectedReference != null) return;
    setState(
      () =>
          _unexpectedReference = widget.newReference?.call() ?? newReference(),
    );
  }

  void _tryAgain() {
    setState(() => _unexpectedReference = null);
    widget.onTryAgain?.call();
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.settings) {
      ConfigMissing(:final name) => _localizedApp(
        home: MissingSettingsScreen(name: name),
      ),
      ConfigInsecure(:final name) => _localizedApp(
        home: MissingSettingsScreen(name: name, isInsecure: true),
      ),
      ConfigReady() when _unexpectedReference != null => _localizedApp(
        home: UnexpectedErrorScreen(
          reference: _unexpectedReference!,
          onTryAgain: _tryAgain,
        ),
      ),
      ConfigReady() => _localizedApp(router: _router),
    };
  }

  Widget _localizedApp({Widget? home, GoRouter? router}) {
    const localizations = [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];
    const supported = AppLocalizations.supportedLocales;
    Locale resolve(Locale? locale, Iterable<Locale> _) {
      // R-ACC-39: any kind of Portuguese starts in pt-PT.
      if (locale?.languageCode == 'pt') return const Locale('pt');
      return const Locale('en');
    }

    Widget wrap(Widget child) {
      final accounts = widget.accounts;
      final settings = widget.settings;
      return MultiRepositoryProvider(
        providers: [
          if (accounts != null)
            RepositoryProvider<AccountRepository>.value(value: accounts),
          if (widget.catalog != null)
            RepositoryProvider<CatalogRepository>.value(value: widget.catalog!),
          if (widget.catalogViews != null)
            RepositoryProvider<CatalogViewStore>.value(
              value: widget.catalogViews!,
            ),
          if (widget.ratings != null)
            RepositoryProvider<RatingRepository>.value(value: widget.ratings!),
          if (settings is ConfigReady)
            RepositoryProvider<Config>.value(value: settings.config),
        ],
        child: child,
      );
    }

    if (router != null) {
      return wrap(
        MaterialApp.router(
          theme: HoppdTheme.light(),
          darkTheme: HoppdTheme.dark(),
          routerConfig: router,
          localizationsDelegates: localizations,
          supportedLocales: supported,
          localeListResolutionCallback: (locales, _) =>
              resolve(locales?.firstOrNull, supported),
        ),
      );
    }

    return MaterialApp(
      theme: HoppdTheme.light(),
      darkTheme: HoppdTheme.dark(),
      home: home,
      localizationsDelegates: localizations,
      supportedLocales: supported,
      localeListResolutionCallback: (locales, _) =>
          resolve(locales?.firstOrNull, supported),
    );
  }
}
