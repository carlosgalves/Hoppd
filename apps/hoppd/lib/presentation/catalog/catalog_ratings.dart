import 'package:flutter/material.dart';

/// Tells Home and Search that a rating changed, so their cards can catch up.
class CatalogRatings extends ChangeNotifier {
  void changed() => notifyListeners();

  static CatalogRatings? maybeOf(BuildContext context) {
    return context
        .getInheritedWidgetOfExactType<_CatalogRatingsScope>()
        ?.notifier;
  }

  static Widget provide({required Widget child}) {
    return _CatalogRatingsHost(child: child);
  }
}

class _CatalogRatingsHost extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_CatalogRatingsHost> createState() => _CatalogRatingsHostState();
}

class _CatalogRatingsHostState extends State<_CatalogRatingsHost> {
  final _ratings = CatalogRatings();

  @override
  void dispose() {
    _ratings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CatalogRatingsScope(notifier: _ratings, child: widget.child);
  }
}

class _CatalogRatingsScope extends InheritedNotifier<CatalogRatings> {
  const new({required CatalogRatings notifier, required super.child})
    : super(notifier: notifier);
}
