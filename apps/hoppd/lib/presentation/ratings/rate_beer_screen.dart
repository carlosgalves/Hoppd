import 'dart:async';

import 'package:design_system/design_system.dart';
import 'package:domain/catalog.dart';
import 'package:domain/core.dart';
import 'package:domain/ratings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hoppd/app/after_sign_in.dart';
import 'package:hoppd/app/failure_messages.dart';
import 'package:hoppd/l10n/generated/app_localizations.dart';
import 'package:hoppd/presentation/ratings/leave_rating.dart';
import 'package:hoppd/presentation/ratings/rate_beer_bloc.dart';
import 'package:hoppd/presentation/ratings/rating_text.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

/// How the form was closed.
enum RateBeerOutcome { left, saved, beerNotAvailable }

Day _deviceToday() => Day.of(DateTime.now());

String _randomId() => const Uuid().v4();

/// The form that rates a beer (UC-RAT-01): the whole screen on a phone, and
/// otherwise a dialog.
class RateBeerScreen extends StatelessWidget {
  const new({
    required this.beerId,
    required this.beerCard,
    this.today = _deviceToday,
    this.newId = _randomId,
    super.key,
  });

  final String beerId;

  /// Shows which beer is rated, above the scores.
  final Widget beerCard;
  final Day Function() today;
  final String Function() newId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RateBeerBloc(
        rateBeer: RateBeer(context.read<RatingRepository>()),
        catalog: context.read<CatalogRepository>(),
        beerId: beerId,
        today: today,
        newId: newId,
      )..add(const RateBeerStarted()),
      child: _RateBeerView(beerCard: beerCard, today: today),
    );
  }
}

class _RateBeerView extends StatefulWidget {
  const new({required this.beerCard, required this.today});

  final Widget beerCard;
  final Day Function() today;

  @override
  State<_RateBeerView> createState() => _RateBeerViewState();
}

class _RateBeerViewState extends State<_RateBeerView> {
  final Map<RatedPart, GlobalKey> _pickers = {
    for (final part in RatedPart.values) part: GlobalKey(),
  };

  Future<void> _close() async {
    final state = context.read<RateBeerBloc>().state;
    switch (state.status) {
      case RateBeerStatus.saving:
        // Nobody could tell afterwards whether it was saved.
        return;
      case RateBeerStatus.saved:
        Navigator.of(context).pop(RateBeerOutcome.saved);
      case RateBeerStatus.beerNotAvailable:
        Navigator.of(context).pop(RateBeerOutcome.beerNotAvailable);
      case RateBeerStatus.editing || RateBeerStatus.failed:
        if (state.isChanged && !await confirmLeavingRating(context)) return;
        if (mounted) Navigator.of(context).pop(RateBeerOutcome.left);
    }
  }

  void _showFirstMissing(RateBeerState state) {
    // After this frame, once its note is there.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final picker = _pickers[state.missing.first]!.currentContext;
      if (picker == null) return;
      unawaited(
        Scrollable.ensureVisible(
          picker,
          duration: HoppdMotion.of(context)
              .duration(context, HoppdMotion.of(context).menu),
          curve: HoppdMotion.of(context).curve,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final compact =
        HoppdWindow.sizeOf(MediaQuery.sizeOf(context).width) ==
        HoppdWindowSize.compact;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_close());
      },
      child: Dialog(
        backgroundColor: colors.background,
        clipBehavior: Clip.antiAlias,
        insetPadding: compact
            ? EdgeInsets.zero
            : EdgeInsets.all(spacing.space24),
        constraints: compact
            ? const BoxConstraints.expand()
            : const BoxConstraints(maxWidth: 448),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            compact ? 0 : spacing.cornerSheet,
          ),
        ),
        child: SafeArea(
          top: compact,
          bottom: compact,
          left: compact,
          right: compact,
          child: BlocConsumer<RateBeerBloc, RateBeerState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.missingAttempts != current.missingAttempts,
            listener: (context, state) {
              if (state.status == RateBeerStatus.saved) {
                unawaited(_close());
              } else if (state.missing.isNotEmpty) {
                _showFirstMissing(state);
              }
            },
            builder: (context, state) {
              final gone = state.status == RateBeerStatus.beerNotAvailable;
              return Column(
                mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(onClose: _close),
                  Flexible(
                    fit: compact ? FlexFit.tight : FlexFit.loose,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        spacing.space16,
                        0,
                        spacing.space16,
                        spacing.space24,
                      ),
                      child: gone
                          ? _BeerNotAvailable(onClose: _close)
                          : _Form(
                              beerCard: widget.beerCard,
                              state: state,
                              today: widget.today,
                              pickers: _pickers,
                            ),
                    ),
                  ),
                  if (!gone) _Footer(state: state),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = HoppdSpacing.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.space16,
        spacing.space8,
        spacing.space4,
        spacing.space8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                l10n.rateBeerTitle,
                style: HoppdTypography.of(context).screenTitle,
              ),
            ),
          ),
          HoppdIconButton(
            icon: Icons.close,
            label: l10n.rateBeerClose,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _BeerNotAvailable extends StatelessWidget {
  const new({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: HoppdNothingToShow(
        title: l10n.beerNotAvailableTitle,
        message: l10n.rateBeerNotAvailableMessage,
        actionLabel: l10n.rateBeerClose,
        onAction: onClose,
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const new({
    required this.beerCard,
    required this.state,
    required this.today,
    required this.pickers,
  });

  final Widget beerCard;
  final RateBeerState state;
  final Day Function() today;
  final Map<RatedPart, GlobalKey> pickers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).toLanguageTag();
    final spacing = HoppdSpacing.of(context);
    final overall = state.overall;

    return AbsorbPointer(
      absorbing: state.status == RateBeerStatus.saving,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          beerCard,
          for (final part in RatedPart.values) ...[
            SizedBox(height: spacing.space24),
            _ScorePicker(key: pickers[part], part: part, state: state),
          ],
          SizedBox(height: spacing.space24),
          HoppdOverallScore(
            label: l10n.ratingOverall,
            emptyText: l10n.ratingGiveAllThreeScores,
            valueText: overall == null
                ? null
                : formatAverage(overall, language),
          ),
          SizedBox(height: spacing.space24),
          _TastedOn(state: state, today: today),
          SizedBox(height: spacing.space24),
          _VesselChoices(state: state),
        ],
      ),
    );
  }
}

class _ScorePicker extends StatelessWidget {
  const new({required this.part, required this.state, super.key});

  final RatedPart part;
  final RateBeerState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).toLanguageTag();
    final name = switch (part) {
      RatedPart.aroma => l10n.ratingAroma,
      RatedPart.taste => l10n.ratingTaste,
      RatedPart.aftertaste => l10n.ratingAftertaste,
    };
    final score = state.scores[part]?.value;
    final scoreText = score == null
        ? l10n.ratingNoScore
        : formatScore(score, language);
    return HoppdScorePicker(
      name: name,
      score: score,
      scoreText: scoreText,
      semanticLabel: score == null
          ? '$name, $scoreText'
          : l10n.ratingOutOfFive(name, scoreText),
      missingNote: state.missing.contains(part)
          ? l10n.ratingMissingScore(name.toLowerCase())
          : null,
      onChanged: (value) =>
          context.read<RateBeerBloc>().add(RateBeerScoreChosen(part, value)),
    );
  }
}

class _TastedOn extends StatelessWidget {
  const new({required this.state, required this.today});

  final RateBeerState state;
  final Day Function() today;

  Future<void> _choose(BuildContext context) async {
    final bloc = context.read<RateBeerBloc>();
    final chosen = await showDatePicker(
      context: context,
      initialDate: state.tastedOn.toDateTime(),
      firstDate: DateTime(1900),
      // R-RAT-10
      lastDate: today().toDateTime(),
    );
    if (chosen != null && !bloc.isClosed) {
      bloc.add(RateBeerDateChosen(Day.of(chosen)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = DateFormat.yMMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(state.tastedOn.toDateTime());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HoppdChoiceField(
          label: l10n.rateBeerTastedOn,
          value: state.tastedOn == today() ? l10n.rateBeerToday(date) : date,
          onPressed: () => _choose(context),
        ),
        _RuleNote(failure: state.failure, code: _tastedOnInFuture),
      ],
    );
  }
}

class _VesselChoices extends StatelessWidget {
  const new({required this.state});

  final RateBeerState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).toLanguageTag();
    final colors = HoppdColors.of(context);
    final spacing = HoppdSpacing.of(context);
    final typography = HoppdTypography.of(context);
    final muted = typography.body.copyWith(color: colors.textMuted);
    final bloc = context.read<RateBeerBloc>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: spacing.space8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.rateBeerVessel, style: typography.label),
            Text(
              l10n.rateBeerOptional,
              style: typography.note.copyWith(color: colors.textMuted),
            ),
          ],
        ),
        SizedBox(height: spacing.fieldLabelGap),
        switch (state.vesselsStatus) {
          RateBeerVessels.loading => Text(
            l10n.rateBeerVesselsLoading,
            style: muted,
          ),
          RateBeerVessels.failed => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.rateBeerVesselsFailed, style: muted),
              HoppdSmallButton(
                label: l10n.commonTryAgain,
                onPressed: () => bloc.add(const RateBeerVesselsRetried()),
              ),
            ],
          ),
          RateBeerVessels.loaded => Wrap(
            spacing: spacing.space8,
            children: [
              for (final vessel in state.vessels)
                HoppdChoice(
                  label: vessel.name(language),
                  isChosen: state.vesselId == vessel.id,
                  onPressed: () => bloc.add(RateBeerVesselChosen(vessel.id)),
                ),
              HoppdChoice(
                label: l10n.rateBeerNoVessel,
                isChosen: state.vesselId == null,
                onPressed: () => bloc.add(const RateBeerVesselChosen(null)),
              ),
            ],
          ),
        },
        _RuleNote(failure: state.failure, code: _vesselNotFound),
      ],
    );
  }
}

const _tastedOnInFuture = 'tasted_on_in_future';
const _vesselNotFound = 'vessel_not_found';

/// Whether a field already shows this failure.
bool _isBesideField(Failure failure) {
  return failure is BreaksRule &&
      (failure.code == _tastedOnInFuture || failure.code == _vesselNotFound);
}

/// Why the server refused this field, below it (ADR 0015).
class _RuleNote extends StatelessWidget {
  const new({required this.failure, required this.code});

  final Failure? failure;
  final String code;

  @override
  Widget build(BuildContext context) {
    final refused = failure;
    if (refused is! BreaksRule || refused.code != code) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsets.only(top: HoppdSpacing.of(context).fieldLabelGap),
      child: HoppdNote.error(
        failureMessage(refused, AppLocalizations.of(context)),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const new({required this.state});

  final RateBeerState state;

  Future<void> _signIn(BuildContext context) async {
    final bloc = context.read<RateBeerBloc>();
    await context.push<void>(signInOver());
    if (!bloc.isClosed) bloc.add(const RateBeerSignedIn());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = HoppdSpacing.of(context);
    final failure = state.failure;
    void save() => context.read<RateBeerBloc>().add(const RateBeerSubmitted());

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: HoppdColors.of(context).divider)),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.space16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (failure != null && !_isBesideField(failure)) ...[
              HoppdMessage(
                text: failure is Unexpected
                    ? '${failureMessage(failure, l10n)} ${failure.reference}'
                    : failureMessage(failure, l10n),
              ),
              SizedBox(height: spacing.space12),
            ],
            if (failure is SignedOut)
              HoppdMainButton(
                label: l10n.signInTitle,
                onPressed: () => unawaited(_signIn(context)),
              )
            else
              HoppdMainButton(
                label: failure == null || failure is BreaksRule
                    ? l10n.rateBeerSubmitButton
                    : l10n.commonTryAgain,
                isWorking: state.status == RateBeerStatus.saving,
                onPressed: save,
              ),
          ],
        ),
      ),
    );
  }
}
