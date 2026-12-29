part of 'beer_bloc.dart';

sealed class BeerEvent extends Equatable {
  const new();
}

final class BeerStarted extends BeerEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class BeerRetried extends BeerEvent {
  const new();

  @override
  List<Object?> get props => [];
}
