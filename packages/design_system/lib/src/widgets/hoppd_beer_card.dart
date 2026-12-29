import 'package:design_system/src/theme/hoppd_colors.dart';
import 'package:design_system/src/theme/hoppd_spacing.dart';
import 'package:design_system/src/theme/hoppd_typography.dart';
import 'package:design_system/src/widgets/hoppd_average.dart';
import 'package:design_system/src/widgets/hoppd_card_surface.dart';
import 'package:design_system/src/widgets/hoppd_flag.dart';
import 'package:design_system/src/widgets/hoppd_link.dart';
import 'package:design_system/src/widgets/hoppd_photo.dart';
import 'package:flutter/material.dart';

enum HoppdBeerCardForm { low, tall, small }

/// One beer in a list. A beer nobody rated shows no ratings.
class HoppdBeerCard extends StatelessWidget {
  const new({
    required this.name,
    required this.brewery,
    required this.onPressed,
    this.image,
    this.style,
    this.family,
    this.abv,
    this.countryCode,
    this.country,
    this.form = HoppdBeerCardForm.low,
    this.isChosen = false,
    this.everyoneLabel,
    this.everyoneText,
    this.everyoneSemanticLabel,
    this.youLabel,
    this.youText,
    this.youSemanticLabel,
    super.key,
  });

  final String name;
  final String brewery;
  final VoidCallback? onPressed;
  final ImageProvider? image;
  final String? style;
  final String? family;
  final String? abv;
  final String? countryCode;
  final String? country;
  final HoppdBeerCardForm form;
  final bool isChosen;
  final String? everyoneLabel;
  final String? everyoneText;
  final String? everyoneSemanticLabel;
  final String? youLabel;
  final String? youText;
  final String? youSemanticLabel;

  String? get classification => style ?? family;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);
    final card = HoppdCardSurface(
      isChosen: isChosen,
      child: switch (form) {
        HoppdBeerCardForm.low => _LowBody(card: this),
        HoppdBeerCardForm.tall => _TallBody(card: this, compact: false),
        HoppdBeerCardForm.small => _TallBody(card: this, compact: true),
      },
    );

    final linked = HoppdLink(
      label: _semanticLabel,
      onPressed: onPressed,
      corner: spacing.cornerControl,
      child: card,
    );

    if (form == HoppdBeerCardForm.small) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final width = !maxWidth.isFinite || maxWidth > spacing.smallCardWidth
              ? spacing.smallCardWidth
              : maxWidth;
          return SizedBox(width: width, child: linked);
        },
      );
    }
    return linked;
  }

  String get _semanticLabel {
    final parts = <String>[name, brewery];
    if (form != HoppdBeerCardForm.small) {
      if (classification != null) {
        parts.add(classification!);
      }
      if (abv != null) {
        parts.add(abv!);
      }
      if (country != null) {
        parts.add(country!);
      }
    }
    if (everyoneSemanticLabel != null) {
      parts.add(everyoneSemanticLabel!);
    }
    if (youSemanticLabel != null) {
      parts.add(youSemanticLabel!);
    }
    return parts.join(', ');
  }
}

class _LowBody extends StatelessWidget {
  const new({required this.card});

  final HoppdBeerCard card;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: spacing.lowBeerCardPhotoHeight),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: spacing.breweryCardImage,
              child: HoppdPhoto(image: card.image),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(spacing.space12),
                child: _BeerText(card: card, compact: false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TallBody extends StatelessWidget {
  const new({required this.card, required this.compact});

  final HoppdBeerCard card;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final spacing = HoppdSpacing.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: compact
              ? spacing.smallBeerCardPhotoHeight
              : spacing.tallBeerCardPhotoHeight,
          child: HoppdPhoto(image: card.image),
        ),
        Padding(
          padding: EdgeInsets.all(spacing.space12),
          child: _BeerText(card: card, compact: compact),
        ),
      ],
    );
  }
}

class _BeerText extends StatelessWidget {
  const new({required this.card, required this.compact});

  final HoppdBeerCard card;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final styleAndAbv = [
      if (!compact && card.classification != null) card.classification,
      if (!compact && card.abv != null) card.abv,
    ].join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(card.name, style: typography.bodyStrong),
        SizedBox(height: spacing.space4),
        Text(
          card.brewery,
          style: typography.note.copyWith(color: colors.textMuted),
        ),
        if (styleAndAbv.isNotEmpty) ...[
          SizedBox(height: spacing.space4),
          Text(
            styleAndAbv,
            style: typography.note.copyWith(color: colors.textMuted),
          ),
        ],
        if (!compact && card.country != null) ...[
          SizedBox(height: spacing.space8),
          Row(
            children: [
              if (card.countryCode != null) ...[
                HoppdFlag(countryCode: card.countryCode!),
                SizedBox(width: spacing.space8),
              ],
              Expanded(
                child: Text(
                  card.country!,
                  style: typography.note.copyWith(color: colors.textMuted),
                ),
              ),
            ],
          ),
        ],
        if (card.everyoneText != null) ...[
          SizedBox(height: spacing.space8),
          _CardRatings(card: card, compact: compact),
        ],
      ],
    );
  }
}

class _CardRatings extends StatelessWidget {
  const new({required this.card, required this.compact});

  final HoppdBeerCard card;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final everyone = _CardAverage(
      label: card.everyoneLabel,
      text: card.everyoneText!,
      semanticLabel: card.everyoneSemanticLabel ?? card.everyoneText!,
    );
    final you = card.youText == null
        ? null
        : _CardAverage(
            label: card.youLabel,
            text: card.youText!,
            semanticLabel: card.youSemanticLabel ?? card.youText!,
          );

    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          everyone,
          if (you != null) ...[SizedBox(height: spacing.space4), you],
        ],
      );
    }

    return Wrap(
      spacing: spacing.space16,
      runSpacing: spacing.space4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [everyone, ?you],
    );
  }
}

class _CardAverage extends StatelessWidget {
  const new({required this.text, required this.semanticLabel, this.label});

  final String? label;
  final String text;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);

    return Wrap(
      spacing: spacing.space8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (label != null)
          Text(
            label!,
            style: typography.note.copyWith(color: colors.textMuted),
          ),
        HoppdAverage(scoreText: text, semanticLabel: semanticLabel),
      ],
    );
  }
}
