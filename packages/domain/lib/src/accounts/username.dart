import 'package:equatable/equatable.dart';

/// A username that follows R-ACC-05 and R-ACC-32, kept as it was typed.
final class Username extends Equatable {
  const new(this.value);

  final String value;

  static final _allowed = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_.]{4,19}$');
  static const _reserved = {'admin', 'hoppd'};

  /// The username, or why it cannot be used.
  static Object check(String value) {
    if (!_allowed.hasMatch(value) || _reserved.contains(value.toLowerCase())) {
      return const UsernameNotAllowed();
    }
    return Username(value);
  }

  @override
  List<Object?> get props => [value];
}

/// The username breaks R-ACC-05 or R-ACC-32.
final class UsernameNotAllowed extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}
