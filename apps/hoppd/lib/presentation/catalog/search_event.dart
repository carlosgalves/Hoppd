part of 'search_bloc.dart';

sealed class SearchEvent extends Equatable {
  const new();
}

final class SearchStarted extends SearchEvent {
  const new({required this.isWide});

  final bool isWide;

  @override
  List<Object?> get props => [isWide];
}

final class SearchWindowChanged extends SearchEvent {
  const new({required this.isWide});

  final bool isWide;

  @override
  List<Object?> get props => [isWide];
}

final class SearchTextChanged extends SearchEvent {
  const new(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class SearchKindChosen extends SearchEvent {
  const new(this.kind);

  final CatalogSearchKind kind;

  @override
  List<Object?> get props => [kind];
}

final class SearchRetried extends SearchEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class SearchMoreAsked extends SearchEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class SearchViewToggled extends SearchEvent {
  const new();

  @override
  List<Object?> get props => [];
}

final class SearchBeerChosen extends SearchEvent {
  const new(this.beerId);

  final String beerId;

  @override
  List<Object?> get props => [beerId];
}

final class SearchBreweryChosen extends SearchEvent {
  const new(this.breweryId);

  final String breweryId;

  @override
  List<Object?> get props => [breweryId];
}

final class SearchPlaceOpened extends SearchEvent {
  const new();

  @override
  List<Object?> get props => [];
}

/// A rating was saved, or the person signed in or out.
final class SearchRatingsRefresh extends SearchEvent {
  const new();

  @override
  List<Object?> get props => [];
}
