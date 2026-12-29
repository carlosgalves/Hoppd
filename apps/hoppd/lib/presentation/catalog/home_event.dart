part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const new();
}

final class HomeStarted extends HomeEvent {
  const new({required this.isWide});

  final bool isWide;

  @override
  List<Object?> get props => [isWide];
}

final class HomeWindowChanged extends HomeEvent {
  const new({required this.isWide});

  final bool isWide;

  @override
  List<Object?> get props => [isWide];
}

final class HomeRetried extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class HomeMoreAsked extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class HomeViewToggled extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class HomeBeerChosen extends HomeEvent {
  const new(this.beerId);

  final String beerId;

  @override
  List<Object?> get props => [beerId];
}

final class HomeBeerOpened extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}

/// A rating was saved, or the person signed in or out.
final class HomeRatingsRefresh extends HomeEvent {
  const new();

  @override
  List<Object?> get props => [];
}
