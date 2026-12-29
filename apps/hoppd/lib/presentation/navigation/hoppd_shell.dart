import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/navigation/hoppd_places.dart';

/// The frame around Home, Search and the pages opened from them.
class HoppdShell extends StatefulWidget {
  const new({
    required this.navigationShell,
    required this.places,
    required this.canAdd,
    required this.canScan,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final List<HoppdPlace> places;
  final bool canAdd;
  final bool canScan;

  @override
  State<HoppdShell> createState() => _HoppdShellState();
}

class _HoppdShellState extends State<HoppdShell> {
  final _addFocus = FocusNode();
  var _addMenuOpen = false;

  @override
  void dispose() {
    _addFocus.dispose();
    super.dispose();
  }

  bool get _isNested {
    final path = GoRouterState.of(context).uri.path;
    return path != '/' && path != '/search';
  }

  void _selectPlace(int index) {
    widget.navigationShell.goBranch(index);
  }

  void _toggleAddMenu() {
    setState(() => _addMenuOpen = !_addMenuOpen);
  }

  void _closeAddMenu() {
    if (!_addMenuOpen) return;
    setState(() => _addMenuOpen = false);
    _addFocus.requestFocus();
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    final place = widget.places[widget.navigationShell.currentIndex];
    context.go(place == HoppdPlace.search ? '/search' : '/');
  }

  List<HoppdNavigationDestination> _destinations(AppLocalizations l10n) {
    return [
      for (final place in widget.places)
        HoppdNavigationDestination(
          label: switch (place) {
            HoppdPlace.home => l10n.navigationHome,
            HoppdPlace.search => l10n.navigationSearch,
            HoppdPlace.shelves => l10n.navigationShelves,
            HoppdPlace.profile => l10n.navigationProfile,
          },
          icon: switch (place) {
            HoppdPlace.home => Icons.home_outlined,
            HoppdPlace.search => Icons.search,
            HoppdPlace.shelves => Icons.bar_chart,
            HoppdPlace.profile => Icons.person_outline,
          },
        ),
    ];
  }

  Widget? _addButton(
    AppLocalizations l10n,
    HoppdAddButtonSize size, {
    bool rise = false,
  }) {
    if (!widget.canAdd) return null;
    return HoppdAddButton(
      label: l10n.navigationAdd,
      isOpen: _addMenuOpen,
      onPressed: _toggleAddMenu,
      size: size,
      rise: rise,
      focusNode: _addFocus,
    );
  }

  List<HoppdAddMenuAction> _addActions(AppLocalizations l10n) {
    return [
      HoppdAddMenuAction(
        label: l10n.addMenuRateBeer,
        icon: Icons.star_outline,
        onPressed: _closeAddMenu,
      ),
      HoppdAddMenuAction(
        label: l10n.addMenuAddBeer,
        icon: Icons.add_box_outlined,
        onPressed: _closeAddMenu,
      ),
      if (widget.canScan)
        HoppdAddMenuAction(
          label: l10n.addMenuScanBeer,
          icon: Icons.qr_code_scanner,
          onPressed: _closeAddMenu,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final size = HoppdWindow.sizeOf(width);
    final destinations = _destinations(l10n);
    final currentIndex = widget.navigationShell.currentIndex;
    final nestedOnPhone =
        _isNested &&
        (size == HoppdWindowSize.compact || size == HoppdWindowSize.medium);
    final phoneBar = size == HoppdWindowSize.compact && !nestedOnPhone;

    Widget navigation;
    Widget body = widget.navigationShell;

    switch (size) {
      case HoppdWindowSize.compact:
        navigation = HoppdNavigationBar(
          destinations: destinations,
          currentIndex: currentIndex,
          onDestinationSelected: _selectPlace,
          addButton: _addButton(l10n, HoppdAddButtonSize.phone, rise: true),
        );
        body = Column(
          children: [
            if (nestedOnPhone)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: l10n.commonBack,
                  onPressed: _goBack,
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  widget.navigationShell,
                  if (_addMenuOpen) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: _closeAddMenu,
                        child: ColoredBox(
                          color: colors.text.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    _AddMenuPosition(
                      size: size,
                      child: HoppdAddMenu(
                        actions: _addActions(l10n),
                        onDismiss: _closeAddMenu,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!nestedOnPhone) navigation,
          ],
        );
      case HoppdWindowSize.medium:
        body = Row(
          children: [
            HoppdNavigationRail(
              destinations: destinations,
              currentIndex: currentIndex,
              onDestinationSelected: _selectPlace,
              addButton: _addButton(l10n, HoppdAddButtonSize.phone),
            ),
            Expanded(
              child: Column(
                children: [
                  if (nestedOnPhone)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: l10n.commonBack,
                        onPressed: _goBack,
                        icon: const Icon(Icons.arrow_back),
                      ),
                    ),
                  Expanded(child: widget.navigationShell),
                ],
              ),
            ),
          ],
        );
      case HoppdWindowSize.expanded:
        body = Row(
          children: [
            HoppdNavigationRail(
              destinations: destinations,
              currentIndex: currentIndex,
              onDestinationSelected: _selectPlace,
              addButton: _addButton(l10n, HoppdAddButtonSize.phone),
            ),
            Expanded(child: widget.navigationShell),
          ],
        );
      case HoppdWindowSize.large:
        body = Column(
          children: [
            Material(
              color: colors.background,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: colors.divider)),
                ),
                child: SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: spacing.topBarHeight,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: HoppdWindow.sideMargin(width),
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.appTitle,
                            style: HoppdTypography.of(context).sectionTitle,
                          ),
                          const Spacer(),
                          HoppdNavigationLinks(
                            destinations: destinations,
                            currentIndex: currentIndex,
                            onDestinationSelected: _selectPlace,
                            addButton: _addButton(l10n, HoppdAddButtonSize.bar),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(child: widget.navigationShell),
          ],
        );
    }

    return PopScope(
      canPop: !_addMenuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _addMenuOpen) {
          _closeAddMenu();
        }
      },
      child: Scaffold(
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            body,
            if (_addMenuOpen && !phoneBar) ...[
              Positioned(
                left:
                    size == HoppdWindowSize.medium ||
                        size == HoppdWindowSize.expanded
                    ? spacing.navigationSideWidth
                    : 0,
                right: 0,
                top: size == HoppdWindowSize.large ? spacing.topBarHeight : 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: _closeAddMenu,
                  child: const ColoredBox(color: Colors.transparent),
                ),
              ),
              _AddMenuPosition(
                size: size,
                child: HoppdAddMenu(
                  actions: _addActions(l10n),
                  onDismiss: _closeAddMenu,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AddMenuPosition extends StatelessWidget {
  const new({required this.size, required this.child});

  final HoppdWindowSize size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return switch (size) {
      HoppdWindowSize.compact => Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: spacing.addButtonRise + spacing.space16,
          ),
          child: child,
        ),
      ),
      HoppdWindowSize.medium || HoppdWindowSize.expanded => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(
            left: spacing.navigationSideWidth + spacing.space8,
          ),
          child: child,
        ),
      ),
      HoppdWindowSize.large => Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: EdgeInsets.only(
            top: spacing.topBarHeight + spacing.space8,
            right: HoppdWindow.sideMargin(width),
          ),
          child: child,
        ),
      ),
    };
  }
}
