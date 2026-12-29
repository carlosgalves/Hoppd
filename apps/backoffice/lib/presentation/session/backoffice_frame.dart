import 'package:backoffice/app/config.dart';
import 'package:backoffice/presentation/session/sign_out.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/accounts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The first place, until the overview exists.
class BackofficePlaceholder extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.all(HoppdSpacing.of(context).space32),
        child: Text('Overview', style: HoppdTypography.of(context).screenTitle),
      ),
    );
  }
}

/// Side menu and the current place.
class BackofficeFrame extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final config = context.read<Config>();
    final session = context.watch<Session?>();
    final email = session?.email ?? '';

    return Scaffold(
      body: Row(
        children: [
          HoppdBackofficeMenu(
            places: const [HoppdBackofficePlace(label: 'Overview')],
            currentIndex: 0,
            onPlaceSelected: (_) {},
            environmentLabel: config.isProduction ? 'Production' : 'Local',
            isProduction: config.isProduction,
            email: email,
            signOutLabel: 'Sign out',
            onSignOut: () => signOutOfBackoffice(context),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
