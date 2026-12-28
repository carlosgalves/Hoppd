import 'dart:async';

import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A round 20 px flag. Screen readers skip it. Unknown codes use `xx`.
class HoppdFlag extends StatefulWidget {
  const new({required this.countryCode, super.key});

  final String countryCode;

  static String assetFor(String countryCode) {
    final code = countryCode.toLowerCase();
    if (code.length != 2) {
      return unknownAsset;
    }
    return 'assets/flags/country/$code.svg';
  }

  static const unknownAsset = 'assets/flags/country/xx.svg';

  @override
  State<HoppdFlag> createState() => _HoppdFlagState();
}

class _HoppdFlagState extends State<HoppdFlag> {
  // Start on the question mark so a missing file is never requested.
  String _asset = HoppdFlag.unknownAsset;

  @override
  void initState() {
    super.initState();
    unawaited(_resolve());
  }

  @override
  void didUpdateWidget(HoppdFlag oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryCode != widget.countryCode) {
      _asset = HoppdFlag.unknownAsset;
      unawaited(_resolve());
    }
  }

  Future<void> _resolve() async {
    final wanted = HoppdFlag.assetFor(widget.countryCode);
    final exists = await _exists(wanted);
    if (!mounted || HoppdFlag.assetFor(widget.countryCode) != wanted) {
      return;
    }
    setState(() => _asset = exists ? wanted : HoppdFlag.unknownAsset);
  }

  static Future<bool> _exists(String asset) async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final assets = manifest.listAssets();
    return assets.contains(asset) ||
        assets.contains('packages/${HoppdTypography.package}/$asset');
  }

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        width: spacing.flag,
        height: spacing.flag,
        child: ClipOval(
          child: SvgPicture.asset(
            _asset,
            package: HoppdTypography.package,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
