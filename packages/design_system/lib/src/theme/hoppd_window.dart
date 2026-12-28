/// Window size classes and side margins. The width of the window decides.
enum HoppdWindowSize { compact, medium, expanded, large }

/// Limits and margins for each window size.
abstract final class HoppdWindow {
  static const compactMax = 600;
  static const mediumMax = 840;
  static const expandedMax = 1200;
  static const lowMaxHeight = 500;

  static HoppdWindowSize sizeOf(double width) {
    if (width < compactMax) return HoppdWindowSize.compact;
    if (width < mediumMax) return HoppdWindowSize.medium;
    if (width < expandedMax) return HoppdWindowSize.expanded;
    return HoppdWindowSize.large;
  }

  static double sideMargin(double width) {
    return switch (sizeOf(width)) {
      HoppdWindowSize.compact => 16,
      HoppdWindowSize.medium => 24,
      HoppdWindowSize.expanded || HoppdWindowSize.large => 32,
    };
  }

  static double formSideMargin(double width) {
    return sizeOf(width) == HoppdWindowSize.compact ? 24 : sideMargin(width);
  }

  static bool isLow(double height) => height < lowMaxHeight;
}
