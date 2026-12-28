import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('window size and side margin follow the width of the window', () {
    expect(HoppdWindow.sizeOf(320), HoppdWindowSize.compact);
    expect(HoppdWindow.sideMargin(320), 16);
    expect(HoppdWindow.sizeOf(600), HoppdWindowSize.medium);
    expect(HoppdWindow.sideMargin(600), 24);
    expect(HoppdWindow.sizeOf(1024), HoppdWindowSize.expanded);
    expect(HoppdWindow.sideMargin(1024), 32);
    expect(HoppdWindow.sizeOf(1440), HoppdWindowSize.large);
    expect(HoppdWindow.sideMargin(1440), 32);
  });
}
