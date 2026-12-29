import 'package:backoffice/app/config.dart';
import 'package:backoffice/presentation/session/sign_in_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Shown when a required setting was left out of the build.
class MissingSettingsScreen extends StatelessWidget {
  const new({required this.name, this.appEnvironment, super.key});

  final String name;
  final String? appEnvironment;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(HoppdWindow.sideMargin(width)),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (appEnvironment != null) ...[
                    EnvironmentBanner(
                      config: Config(
                        appEnvironment: appEnvironment!,
                        supabaseUrl: '',
                        supabasePublishableKey: '',
                      ),
                    ),
                    SizedBox(height: spacing.space16),
                  ],
                  Text(
                    "The Backoffice can't start",
                    style: HoppdTypography.of(context).screenTitle,
                  ),
                  SizedBox(height: spacing.space16),
                  Text(
                    'The setting $name is missing.',
                    style: HoppdTypography.of(context).body,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
