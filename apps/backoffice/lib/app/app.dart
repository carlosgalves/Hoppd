import 'dart:async';

import 'package:backoffice/app/config.dart';
import 'package:backoffice/app/router.dart';
import 'package:backoffice/presentation/session/sign_in_screen.dart';
import 'package:backoffice/presentation/start/localhost_screen.dart';
import 'package:backoffice/presentation/start/missing_settings_screen.dart';
import 'package:backoffice/presentation/start/restore_failed_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:domain/backoffice.dart';
import 'package:domain/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Backoffice: settings, sign-in, and the frame.
class BackofficeApp extends StatefulWidget {
  const new({
    required this.settings,
    this.accounts,
    this.admins,
    this.router,
    this.runningOnLocalhost = true,
    super.key,
  });

  final ConfigRead settings;
  final AccountRepository? accounts;
  final AdminRepository? admins;
  final GoRouter? router;
  final bool runningOnLocalhost;

  @override
  State<BackofficeApp> createState() => _BackofficeAppState();
}

class _BackofficeAppState extends State<BackofficeApp> {
  final _session = ValueNotifier<Session?>(null);
  GoRouter? _router;
  var _ownsRouter = false;
  var _restoring = false;
  Failure? _restoreFailure;

  @override
  void initState() {
    super.initState();
    _session.value = widget.accounts?.currentSession;
    _ownsRouter = widget.router == null;
    _router = widget.router ?? _createRouter();
    if (widget.accounts != null && widget.admins != null) {
      _restoring = true;
      unawaited(_restore());
    }
  }

  Future<void> _restore() async {
    final accounts = widget.accounts;
    final admins = widget.admins;
    if (accounts == null || admins == null) return;
    final result = await RestoreBackofficeSession(accounts, admins)();
    if (!mounted) return;
    setState(() {
      _restoring = false;
      _session.value = accounts.currentSession;
      _restoreFailure = switch (result) {
        Failed(:final failure) => failure,
        Ok() => null,
      };
    });
  }

  GoRouter _createRouter() {
    return createRouter(
      refresh: _session,
      isSignedIn: () => _session.value?.isAdmin == true,
      runningOnLocalhost: widget.runningOnLocalhost,
    );
  }

  @override
  void dispose() {
    if (_ownsRouter) {
      _router?.dispose();
    }
    _session.dispose();
    super.dispose();
  }

  void _onSession(Session? session) {
    if (session != null && !session.isAdmin) {
      final accounts = widget.accounts;
      if (accounts != null) {
        unawaited(accounts.signOut(allDevices: false));
      }
      setState(() => _session.value = null);
      return;
    }
    setState(() => _session.value = session);
  }

  @override
  Widget build(BuildContext context) {
    return switch (widget.settings) {
      ConfigMissing(:final name, :final appEnvironment) => MaterialApp(
        theme: HoppdTheme.light(),
        darkTheme: HoppdTheme.dark(),
        home: MissingSettingsScreen(name: name, appEnvironment: appEnvironment),
      ),
      ConfigReady(:final config)
          when widget.accounts == null || widget.admins == null =>
        MaterialApp(
          theme: HoppdTheme.light(),
          darkTheme: HoppdTheme.dark(),
          home: _StartFailedScreen(config: config),
        ),
      ConfigReady(:final config) when !widget.runningOnLocalhost => MaterialApp(
        theme: HoppdTheme.light(),
        darkTheme: HoppdTheme.dark(),
        home: LocalhostScreen(config: config),
      ),
      ConfigReady(:final config) when _restoring => MaterialApp(
        theme: HoppdTheme.light(),
        darkTheme: HoppdTheme.dark(),
        home: _RestoringScreen(config: config),
      ),
      ConfigReady(:final config) when _restoreFailure != null => MaterialApp(
        theme: HoppdTheme.light(),
        darkTheme: HoppdTheme.dark(),
        home: RestoreFailedScreen(
          config: config,
          failure: _restoreFailure!,
          onTryAgain: () {
            setState(() {
              _restoring = true;
              _restoreFailure = null;
            });
            unawaited(_restore());
          },
        ),
      ),
      ConfigReady(:final config) => _signedInApp(config),
    };
  }

  Widget _signedInApp(Config config) {
    final accounts = widget.accounts;
    final admins = widget.admins;
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<Config>.value(value: config),
        if (accounts != null)
          RepositoryProvider<AccountRepository>.value(value: accounts),
        if (admins != null)
          RepositoryProvider<AdminRepository>.value(value: admins),
      ],
      child: StreamBuilder<Session?>(
        stream: accounts?.watchSession(),
        builder: (context, snapshot) {
          final next = snapshot.data ?? accounts?.currentSession;
          if (next?.userId != _session.value?.userId ||
              next?.isAdmin != _session.value?.isAdmin) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _onSession(next);
            });
          }
          return RepositoryProvider<Session?>.value(
            value: _session.value,
            child: MaterialApp.router(
              theme: HoppdTheme.light(),
              darkTheme: HoppdTheme.dark(),
              routerConfig: _router,
            ),
          );
        },
      ),
    );
  }
}

class _RestoringScreen extends StatelessWidget {
  const new({required this.config});

  final Config config;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(HoppdSpacing.of(context).space32),
        child: EnvironmentBanner(config: config),
      ),
    );
  }
}

class _StartFailedScreen extends StatelessWidget {
  const new({required this.config});

  final Config config;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(spacing.space32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EnvironmentBanner(config: config),
            SizedBox(height: spacing.space16),
            Text(
              "The Backoffice can't start",
              style: HoppdTypography.of(context).screenTitle,
            ),
          ],
        ),
      ),
    );
  }
}
