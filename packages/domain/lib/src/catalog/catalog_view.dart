/// Whether beers show as a list or a grid (R-CAT-51).
enum CatalogView { list, grid }

/// The list or grid choice, kept only on the device (R-CAT-51, R-ACC-41).
abstract class CatalogViewStore {
  /// The saved choice, or null if nobody has chosen.
  Future<CatalogView?> read();

  /// Saves the choice on this device.
  Future<void> save(CatalogView view);
}

/// Until someone chooses, wide windows show a grid and narrow ones a list.
CatalogView catalogViewOrDefault({
  required CatalogView? chosen,
  required bool isWide,
}) {
  if (chosen != null) return chosen;
  return isWide ? CatalogView.grid : CatalogView.list;
}
