part of 'beer_bloc.dart';

sealed class BeerEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class BeerStarted extends BeerEvent {
  const new();
}

final class BeerRetried extends BeerEvent {
  const new();
}

/// The person signed in or out while the beer was open.
final class BeerSessionChanged extends BeerEvent {
  const new();
}

/// Rate this beer or Rate again was pressed.
final class BeerRateChosen extends BeerEvent {
  const new();
}

/// What [BeerPrompt] asked for is open, so it isn't opened twice.
final class BeerPromptShown extends BeerEvent {
  const new();
}

final class BeerRated extends BeerEvent {
  const new();
}
