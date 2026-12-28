import 'package:hoppd/app/config.dart';
import 'package:hoppd/app/dependencies.dart';
import 'package:hoppd/app/dependencies_web.dart';

/// Creates the Android app's dependencies. The only file that may import
/// `data_local`, once the device database exists.
Future<Dependencies> createAndroidDependencies(Config config) {
  return createDependencies(config);
}
