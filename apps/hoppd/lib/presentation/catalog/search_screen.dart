import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';

/// Placeholder at `/search` until Search exists.
class SearchScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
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
      title: l10n.navigationSearch,
      color: HoppdColors.of(context).text,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.navigationSearch,
                style: HoppdTypography.of(context).screenTitle,
              ),
              SizedBox(height: HoppdSpacing.of(context).space16),
              HoppdTextField(
                key: const Key('search-kept-state'),
                label: l10n.navigationSearch,
                controller: _kept,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
