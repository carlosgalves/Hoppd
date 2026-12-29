import 'package:equatable/equatable.dart';

/// A score from 0.5 to 5 in half steps (R-RAT-01).
final class Score extends Equatable {
  const new _(this.value);

  /// Lowest score that can be chosen.
  static const min = 0.5;

  /// Highest score that can be chosen.
  static const max = 5.0;

  /// Distance between two scores that can be chosen.
  static const step = 0.5;

  final double value;

  /// The score, or why it cannot be used.
  static Object check(num value) {
    final doubled = value * 2;
    final halves = doubled.round();
    if ((doubled - halves).abs() > 1e-9) {
      return const ScoreNotAllowed();
    }
    if (halves < 1 || halves > 10) {
      return const ScoreNotAllowed();
    }
    return Score._(halves / 2);
  }

  @override
  List<Object?> get props => [value];
}

/// The score breaks R-RAT-01.
final class ScoreNotAllowed extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}
