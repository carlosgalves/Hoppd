part of 'beer_bloc.dart';

/// What the page opens over the beer.
enum BeerPrompt { none, signIn, rate }

sealed class BeerState extends Equatable {
  const new();
}

final class BeerLoading extends BeerState {
  const new();

  @override
  List<Object?> get props => [];
}

final class BeerLoaded extends BeerState {
  const new({
    required this.beer,
    this.hasOwnRating = false,
    this.prompt = BeerPrompt.none,
  });

  final CatalogBeerDetail beer;

  /// Whether the signed-in User rated this beer before.
  final bool hasOwnRating;
  final BeerPrompt prompt;

  BeerLoaded copyWith({bool? hasOwnRating, BeerPrompt? prompt}) {
    return BeerLoaded(
      beer: beer,
      hasOwnRating: hasOwnRating ?? this.hasOwnRating,
      prompt: prompt ?? this.prompt,
    );
  }

  @override
  List<Object?> get props => [beer, hasOwnRating, prompt];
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
