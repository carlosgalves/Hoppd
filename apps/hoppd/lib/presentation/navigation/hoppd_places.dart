import 'package:flutter/foundation.dart';

/// A place in the navigation. A place appears only once it has something to show.
enum HoppdPlace { home, search, shelves, profile }

/// Places that have something to show. Later issues add Shelves and Profile.
const List<HoppdPlace> hoppdVisiblePlaces = [
  HoppdPlace.home,
  HoppdPlace.search,
];

/// Whether the add button has something to open. Rating turns this on.
const hoppdCanAdd = false;

/// Scanning depends on the device, not on the width of the window.
bool hoppdCanScan(TargetPlatform platform) {
  return platform == TargetPlatform.android || platform == TargetPlatform.iOS;
}
