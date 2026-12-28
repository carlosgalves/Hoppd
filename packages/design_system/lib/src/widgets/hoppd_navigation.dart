import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One place in the navigation: Home, Search, Shelves or Profile.
class HoppdNavigationDestination {
  const new({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

enum _HoppdNavigationKind { bar, rail, links }

/// The bar at the bottom on phones.
class HoppdNavigationBar extends StatelessWidget {
  const new({
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.addButton,
    super.key,
  });

  final List<HoppdNavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? addButton;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    return Material(
      color: colors.background,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.divider)),
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: spacing.navigationBarHeight),
            child: _HoppdNavigationItems(
              kind: _HoppdNavigationKind.bar,
              destinations: destinations,
              currentIndex: currentIndex,
              onDestinationSelected: onDestinationSelected,
              addButton: addButton,
            ),
          ),
        ),
      ),
    );
  }
}

/// The narrow bar at the side on tablets.
class HoppdNavigationRail extends StatelessWidget {
  const new({
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.addButton,
    super.key,
  });

  final List<HoppdNavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? addButton;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);

    return Material(
      color: colors.background,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: colors.divider)),
        ),
        child: SafeArea(
          right: false,
          child: SizedBox(
            width: spacing.navigationSideWidth,
            child: _HoppdNavigationItems(
              kind: _HoppdNavigationKind.rail,
              destinations: destinations,
              currentIndex: currentIndex,
              onDestinationSelected: onDestinationSelected,
              addButton: addButton,
            ),
          ),
        ),
      ),
    );
  }
}

/// The links in the top bar of wide windows.
class HoppdNavigationLinks extends StatelessWidget {
  const new({
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.addButton,
    super.key,
  });

  final List<HoppdNavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? addButton;

  @override
  Widget build(BuildContext context) {
    return _HoppdNavigationItems(
      kind: _HoppdNavigationKind.links,
      destinations: destinations,
      currentIndex: currentIndex,
      onDestinationSelected: onDestinationSelected,
      addButton: addButton,
    );
  }
}

class _HoppdNavigationItems extends StatelessWidget {
  const new({
    required this.kind,
    required this.destinations,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.addButton,
  });

  final _HoppdNavigationKind kind;
  final List<HoppdNavigationDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget? addButton;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    final children = <Widget>[];
    final addAt = destinations.length ~/ 2;

    for (var index = 0; index < destinations.length; index++) {
      if (addButton != null && index == addAt) {
        children.add(addButton!);
      }
      children.add(
        _HoppdNavigationItem(
          kind: kind,
          destination: destinations[index],
          isCurrent: index == currentIndex,
          onPressed: () => onDestinationSelected(index),
        ),
      );
    }
    if (addButton != null && addAt == destinations.length) {
      children.add(addButton!);
    }

    if (kind == _HoppdNavigationKind.rail) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.space16),
        child: Column(
          children: [
            for (final child in children) ...[
              child,
              SizedBox(height: spacing.space8),
            ],
          ],
        ),
      );
    }

    return Row(
      mainAxisAlignment: kind == _HoppdNavigationKind.links
          ? MainAxisAlignment.end
          : MainAxisAlignment.spaceEvenly,
      children: [
        for (final child in children)
          if (kind == _HoppdNavigationKind.links)
            Padding(
              padding: EdgeInsets.only(left: spacing.space8),
              child: child,
            )
          else
            Expanded(child: child),
      ],
    );
  }
}

class _HoppdNavigationItem extends StatefulWidget {
  const new({
    required this.kind,
    required this.destination,
    required this.isCurrent,
    required this.onPressed,
  });

  final _HoppdNavigationKind kind;
  final HoppdNavigationDestination destination;
  final bool isCurrent;
  final VoidCallback onPressed;

  @override
  State<_HoppdNavigationItem> createState() => _HoppdNavigationItemState();
}

class _HoppdNavigationItemState extends State<_HoppdNavigationItem> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final isLinks = widget.kind == _HoppdNavigationKind.links;
    final fill = widget.isCurrent ? colors.primary : Colors.transparent;
    final foreground = widget.isCurrent ? colors.onPrimary : colors.textMuted;
    final labelStyle =
        (widget.isCurrent ? typography.bodyStrong : typography.note).copyWith(
          color: widget.isCurrent ? colors.text : colors.textMuted,
        );

    final icon = Icon(
      widget.destination.icon,
      size: spacing.icon,
      color: isLinks && widget.isCurrent ? colors.onPrimary : foreground,
    );

    final content = isLinks
        ? DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(spacing.cornerControl),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: spacing.space12,
                vertical: spacing.space8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  SizedBox(width: spacing.space8),
                  Text(
                    widget.destination.label,
                    style: typography.button.copyWith(
                      color: widget.isCurrent ? colors.onPrimary : colors.text,
                    ),
                  ),
                ],
              ),
            ),
          )
        : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(spacing.cornerControl),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.space16,
                    vertical: spacing.space4,
                  ),
                  child: Icon(
                    widget.destination.icon,
                    size: spacing.icon,
                    color: widget.isCurrent ? colors.onPrimary : colors.text,
                  ),
                ),
              ),
              SizedBox(height: spacing.space4),
              Text(
                widget.destination.label,
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ],
          );

    return Semantics(
      button: true,
      selected: widget.isCurrent,
      label: widget.destination.label,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (focused) => setState(() => _focused = focused),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onPressed,
          child: HoppdFocusRing(
            focused: _focused,
            corner: spacing.cornerControl,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: spacing.touchTarget,
                minHeight: spacing.touchTarget,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
