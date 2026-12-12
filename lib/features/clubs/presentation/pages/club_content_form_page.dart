import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_content.dart';
import '../../domain/entities/club_failure.dart';
import '../../domain/validators/club_validators.dart';
import '../bloc/club_content_form/club_content_form_bloc.dart';
import '../widgets/club_rows.dart';
import '../widgets/club_texts.dart';

/// «Crear evento» (CLUB-030), «Crear reto» (CLUB-031) y «Nuevo destacado»
/// (CLUB-032).
class ClubContentFormPage extends StatelessWidget {
  const ClubContentFormPage({super.key, required this.args});

  final ClubContentFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<ClubContentFormBloc>()
          ..add(ClubContentFormStarted(args.kind, args.clubId)),
    child: _ContentFormView(kind: args.kind),
  );
}

class _ContentFormView extends StatelessWidget {
  const _ContentFormView({required this.kind});

  final ClubContentKind kind;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubContentFormBloc>();
    final state = context.watch<ClubContentFormBloc>().state;
    final saving = state.status == ClubContentFormStatus.saving;
    final (title, submit, done) = switch (kind) {
      ClubContentKind.event => (
        s.clubCreateEvent,
        s.clubCreateSubmit,
        s.clubEventCreated,
      ),
      ClubContentKind.challenge => (
        s.clubCreateChallenge,
        s.clubCreateSubmit,
        s.clubChallengeCreated,
      ),
      ClubContentKind.highlight => (
        s.clubNewHighlight,
        s.clubPublish,
        s.clubHighlightPublished,
      ),
    };
    return BlocListener<ClubContentFormBloc, ClubContentFormState>(
      listenWhen: (a, b) =>
          a.status != b.status || a.mediaFailedId != b.mediaFailedId,
      listener: (context, b) {
        if (b.status == ClubContentFormStatus.saved) {
          showElsaToast(context, message: done);
          Navigator.of(context).pop();
        } else if (b.status == ClubContentFormStatus.editing &&
            b.failure == null) {
          showElsaToast(
            context,
            message: s.comingSoon,
            status: ElsaStatus.info,
          );
        }
      },
      child: ElsaUnsavedChangesScope(
        dirty: state.dirty,
        title: s.unsavedTitle,
        message: s.unsavedMessage,
        discardLabel: s.unsavedDiscard,
        keepLabel: s.unsavedKeep,
        child: ElsaPageScaffold(
          title: title,
          actions: [
            ElsaButton(
              label: submit,
              expand: true,
              loading: saving,
              onPressed: () => bloc.add(const ClubContentFormSubmitted()),
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in _fields(s, bloc, state, saving)) ...[w, clubGap],
              if (state.failure case final failure?)
                ElsaNotice(
                  message: switch (failure.type) {
                    ClubFailureType.offline => s.clubOffline,
                    ClubFailureType.forbidden => s.clubForbidden,
                    _ => s.clubContentFailed,
                  },
                  kind: ElsaNoticeKind.danger,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(
    AppStrings s,
    ClubContentFormBloc bloc,
    ClubContentFormState state,
    bool saving,
  ) {
    final f = state.fields;
    void edit(ClubContentFields x) => bloc.add(ClubContentFieldsChanged(x));

    Widget field(
      ClubContentField id, {
      required String label,
      required String hint,
      required ClubContentFields Function(String) change,
      int max = 0,
      int min = 1,
      bool multiline = false,
      TextInputType? keyboard,
      List<TextInputFormatter>? format,
    }) => ElsaTextField(
      key: ValueKey(id),
      label: label,
      placeholder: hint,
      enabled: !saving,
      minLines: multiline ? 3 : null,
      maxLines: multiline ? 6 : 1,
      keyboardType: multiline ? TextInputType.multiline : keyboard,
      textInputAction: multiline ? null : TextInputAction.next,
      inputFormatters: format,
      errorText: clubFieldError(s, state.errors[id], min: min, max: max),
      onChanged: (v) => edit(change(v)),
    );

    switch (kind) {
      case ClubContentKind.event:
        return [
          field(
            ClubContentField.name,
            label: s.clubName,
            hint: s.clubEventNameHint,
            min: ClubValidators.minName,
            max: ClubValidators.maxName,
            change: (v) => f.copyWith(name: v),
          ),
          field(
            ClubContentField.when,
            label: s.clubDate,
            hint: s.clubDateHint,
            keyboard: TextInputType.number,
            format: const [ElsaDigitsMask.moment],
            change: (v) => f.copyWith(when: v),
          ),
          field(
            ClubContentField.place,
            label: s.clubPlace,
            hint: s.clubPlaceHint,
            max: ClubValidators.maxPlace,
            change: (v) => f.copyWith(place: v),
          ),
          field(
            ClubContentField.description,
            label: s.clubDescription,
            hint: s.clubEventDescriptionHint,
            max: ClubValidators.maxDescription,
            multiline: true,
            change: (v) => f.copyWith(description: v),
          ),
        ];
      case ClubContentKind.challenge:
        return [
          field(
            ClubContentField.description,
            label: s.clubDescription,
            hint: s.clubChallengeDescriptionHint,
            max: ClubValidators.maxDescription,
            multiline: true,
            change: (v) => f.copyWith(description: v),
          ),
          field(
            ClubContentField.when,
            label: s.clubRange,
            hint: s.clubRangeHint,
            keyboard: TextInputType.number,
            format: const [ElsaDigitsMask.dateRange],
            change: (v) => f.copyWith(when: v),
          ),
          ElsaSegmented<ClubChallengeMetric>(
            options: metricOptions(s),
            selected: f.metric,
            semanticLabel: s.clubMetricLabel,
            onChanged: saving ? null : (m) => edit(f.copyWith(metric: m)),
          ),
          field(
            ClubContentField.goal,
            label: s.clubChallengeGoal,
            // La unidad del ejemplo sigue a lo elegido (propuesto).
            hint: s.clubGoalHint(
              hours: f.metric == ClubChallengeMetric.time,
              meters: f.metric == ClubChallengeMetric.elevation,
            ),
            keyboard: TextInputType.number,
            change: (v) => f.copyWith(goal: v),
          ),
        ];
      case ClubContentKind.highlight:
        final photo = f.highlight == ClubHighlightKind.photo;
        final missing = state.errors.containsKey(ClubContentField.media);
        return [
          ElsaSegmented<ClubHighlightKind>(
            options: {
              ClubHighlightKind.text: s.clubText,
              ClubHighlightKind.photo: s.clubPhotoKind,
              ClubHighlightKind.route: s.clubRouteKind,
            },
            selected: f.highlight,
            semanticLabel: s.clubHighlightKindLabel,
            onChanged: saving ? null : (k) => edit(f.copyWith(highlight: k)),
          ),
          if (f.highlight != ClubHighlightKind.text)
            ElsaButton(
              label: photo ? s.clubPickPhoto : s.clubPickRoute,
              icon: photo ? ElsaIcons.image : ElsaIcons.mapPin,
              variant: ElsaButtonVariant.outlineNeutral,
              expand: true,
              onPressed: saving
                  ? null
                  : () => bloc.add(const ClubContentMediaRequested()),
            ),
          if (missing)
            ElsaNotice(
              message: photo ? s.clubPickPhotoError : s.clubPickRouteError,
              kind: ElsaNoticeKind.danger,
            ),
          field(
            ClubContentField.description,
            label: s.clubText,
            hint: s.clubTextHint,
            max: ClubValidators.maxText,
            multiline: true,
            change: (v) => f.copyWith(description: v),
          ),
          ElsaCheckbox(
            value: f.pinned,
            label: s.clubPinTop,
            onChanged: saving ? null : (v) => edit(f.copyWith(pinned: v)),
          ),
          _Secondary(s.clubPinOrder),
        ];
    }
  }
}

class _Secondary extends StatelessWidget {
  const _Secondary(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.elsaText.bodySm.copyWith(
      color: context.elsaColors.textSecondary,
    ),
  );
}
