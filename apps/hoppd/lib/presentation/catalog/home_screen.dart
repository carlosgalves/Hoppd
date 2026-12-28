import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/start/account_session_actions.dart';

/// Placeholder at `/` until Home exists.
class HomeScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _kept = TextEditingController();

  @override
  void dispose() {
    _kept.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final l10n = AppLocalizations.of(context);

    return Title(
      title: l10n.navigationHome,
      color: HoppdColors.of(context).text,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.appTitle,
                style: HoppdTypography.of(context).screenTitle,
              ),
              SizedBox(height: HoppdSpacing.of(context).space16),
              HoppdTextField(
                key: const Key('home-kept-state'),
                label: l10n.navigationHome,
                controller: _kept,
              ),
              SizedBox(height: HoppdSpacing.of(context).space16),
              HoppdSecondButton(
                label: l10n.beerPlaceholderOpen,
                onPressed: () => context.go('/beers/placeholder'),
                expand: false,
              ),
              const AccountSessionActions(),
            ],
          ),
        ),
      ),
    );
  }
}
