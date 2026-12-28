import 'package:equatable/equatable.dart';

/// A password that follows R-ACC-08. There is no rule about which kinds.
final class Password extends Equatable {
  const new(this.value);

  final String value;

  /// The password, or why it cannot be used.
  static Object check(String value) {
    if (value.length < 8 || value.length > 64) {
      return const PasswordNotAllowed();
    }
    return Password(value);
  }

  @override
  List<Object?> get props => [value];
}

/// The password breaks R-ACC-08.
final class PasswordNotAllowed extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}
