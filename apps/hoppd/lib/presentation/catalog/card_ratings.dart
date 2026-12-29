import 'package:domain/accounts.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/ratings/rating_text.dart';

/// Everyone's overall average, and the User's own if they rated the beer.
class CardRatings {
  const new({
    required this.everyoneText,
    required this.everyoneSemanticLabel,
    this.youText,
    this.youSemanticLabel,
  });

  final String everyoneText;
  final String everyoneSemanticLabel;
  final String? youText;
  final String? youSemanticLabel;
}

/// The ratings a card shows, or null when nobody rated the beer.
CardRatings? cardRatings({
  required AppLocalizations l10n,
  required String language,
  BeerScores? scores,
  double? ownOverall,
}) {
  if (scores == null) return null;
  final everyoneText = formatAverage(scores.overall, language);
  final youText = ownOverall == null
      ? null
      : formatAverage(ownOverall, language);
  return CardRatings(
    everyoneText: everyoneText,
    everyoneSemanticLabel: l10n.ratingCardEveryone(everyoneText),
    youText: youText,
    youSemanticLabel: youText == null ? null : l10n.ratingCardYou(youText),
  );
}
