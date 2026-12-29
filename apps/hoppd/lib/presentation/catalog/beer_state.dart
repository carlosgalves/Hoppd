part of 'beer_bloc.dart';

sealed class BeerState extends Equatable {
  const new();
}

final class BeerLoading extends BeerState {
  const new();

  @override
  List<Object?> get props => [];
}

final class BeerLoaded extends BeerState {
  const new({required this.beer});

  final CatalogBeerDetail beer;

  @override
  List<Object?> get props => [beer];
}

final class BeerFailed extends BeerState {
  const new({required this.failure});

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class BeerNotAvailable extends BeerState {
  const new();

  @override
  List<Object?> get props => [];
}
