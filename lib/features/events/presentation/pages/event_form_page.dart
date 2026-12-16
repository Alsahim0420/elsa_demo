import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/presentation/widgets/pro_sheets.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../challenges/presentation/widgets/challenge_sheets.dart';
import '../../../clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_failure.dart';
import '../../domain/services/event_rules.dart';
import '../../domain/validators/event_validators.dart';
import '../bloc/event_form/event_form_bloc.dart';
import '../widgets/event_texts.dart';

/// «Crear evento» (EVT-005, con EVT-004 para el staff de ELSA) y editar
/// (propuesto).
class EventFormPage extends StatelessWidget {
  const EventFormPage({super.key, this.args = const EventFormArgs()});

  final EventFormArgs args;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => sl<EventFormBloc>()
          ..add(EventFormStarted(eventId: args.eventId, clubId: args.clubId)),
      ),
      // «Clubes aliados»: los míos.
      BlocProvider(
        create: (_) => sl<MyClubsBloc>()..add(const MyClubsStarted()),
      ),
    ],
    child: BlocBuilder<EventFormBloc, EventFormState>(
      buildWhen: (a, b) =>
          a.status != b.status && b.status != EventFormStatus.saving,
      builder: (context, state) => switch (state.status) {
        EventFormStatus.loading => ElsaPageScaffold(
          title: context.strings.eventCreate,
          body: const ClubListSkeleton(),
        ),
        EventFormStatus.failure => ElsaPageScaffold(
          title: context.strings.eventEdit,
          body: ClubState.error(
            title: context.strings.eventLoadError,
            message: context.strings.clubsErrorBody,
            actionLabel: context.strings.retry,
            onAction: () => context.read<EventFormBloc>().add(
              EventFormStarted(eventId: args.eventId, clubId: args.clubId),
            ),
          ),
        ),
        _ => const _FormView(),
      },
    ),
  );
}

class _FormView extends StatefulWidget {
  const _FormView();

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  late final EventFields _initial = context.read<EventFormBloc>().state.fields;
  late final _name = TextEditingController(text: _initial.name);
  late final _date = TextEditingController(text: _initial.date);
  late final _time = TextEditingController(text: _initial.time);
  late final _place = TextEditingController(text: _initial.place);
  late final _distance = TextEditingController(text: _initial.distance);
  late final _capacity = TextEditingController(text: _initial.capacity);
  late final _description = TextEditingController(text: _initial.description);
  late final _price = TextEditingController(text: _initial.price);
  late final _discount = TextEditingController(text: _initial.discount);
  late final _url = TextEditingController(text: _initial.url);
  final _rule = TextEditingController();
  final _sponsor = TextEditingController();
  final _search = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _name,
      _date,
      _time,
      _place,
      _distance,
      _capacity,
      _description,
      _price,
      _discount,
      _url,
      _rule,
      _sponsor,
      _search,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<EventFormBloc>();
    final state = context.watch<EventFormBloc>().state;
    final saving = state.status == EventFormStatus.saving;
    final creating = state.editing == null;
    final step = state.step;

    return MultiBlocListener(
      listeners: [
        BlocListener<EventFormBloc, EventFormState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == EventFormStatus.saved,
          listener: (context, state) {
            showElsaToast(
              context,
              message: state.inviteFailed
                  ? s.eventInviteFailed
                  : (creating ? s.eventCreated : s.eventSaved),
              status: state.inviteFailed
                  ? ElsaStatus.warning
                  : ElsaStatus.success,
            );
            final nav = Navigator.of(context);
            if (creating && state.saved != null) {
              nav.pushReplacementNamed(
                AppRoutes.event,
                arguments: EventArgs(state.saved!.id),
              );
            } else {
              nav.pop();
            }
          },
        ),
        // Límite de eventos propios en Freemium: el muro de Pro y, si
        // compra, vuelve a guardar.
        BlocListener<EventFormBloc, EventFormState>(
          listenWhen: (a, b) =>
              a.failure != b.failure &&
              b.failure?.type == EventFailureType.planLimit,
          listener: (context, state) async {
            final bloc = context.read<EventFormBloc>();
            if (await requestPro(context, ProFeature.events) &&
                !bloc.isClosed) {
              bloc.add(const EventFormSubmitted());
            }
          },
        ),
        BlocListener<EventFormBloc, EventFormState>(
          listenWhen: (a, b) => a.sponsorFailedId != b.sponsorFailedId,
          listener: (context, state) => showElsaToast(
            context,
            message: state.sponsorFailure?.type == EventFailureType.unavailable
                ? s.comingSoon
                : s.eventSaveFailed,
            status: ElsaStatus.danger,
          ),
        ),
      ],
      child: ElsaUnsavedChangesScope(
        dirty: state.dirty,
        title: s.unsavedTitle,
        message: s.unsavedMessage,
        discardLabel: s.unsavedDiscard,
        keepLabel: s.unsavedKeep,
        child: ElsaPageScaffold(
          title: creating ? s.eventCreate : s.eventEdit,
          actions: [
            if (!creating)
              ElsaButton(
                label: s.saveChanges,
                expand: true,
                loading: saving,
                onPressed: () => bloc.add(const EventFormSubmitted()),
              )
            else if (step == EventFormStep.invite) ...[
              ElsaButton(
                label: s.eventInviteCount(state.invited.length),
                expand: true,
                loading: saving,
                onPressed: state.invited.isEmpty
                    ? null
                    : () => bloc.add(const EventFormSubmitted()),
              ),
              ElsaButton(
                label: s.eventSkip,
                variant: ElsaButtonVariant.text,
                expand: true,
                onPressed: saving
                    ? null
                    : () => bloc.add(const EventFormSubmitted(invite: false)),
              ),
            ] else
              ElsaButton(
                label: s.eventNext,
                expand: true,
                onPressed: () => bloc.add(
                  EventStepRequested(EventFormStep.values[step.index + 1]),
                ),
              ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.eventStep(step.index + 1, EventFormStep.values.length),
                style: context.elsaText.caption.copyWith(
                  color: context.elsaColors.textSecondary,
                ),
              ),
              const SizedBox(height: ElsaSpace.space2),
              ElsaChipTabs<EventFormStep>(
                options: {
                  EventFormStep.data: s.eventStepData,
                  EventFormStep.sponsors: s.eventStepSponsors,
                  EventFormStep.invite: s.eventStepInvite,
                },
                selected: step,
                semanticLabel: s.eventSteps,
                onChanged: (x) => bloc.add(EventStepRequested(x)),
              ),
              clubGap,
              ...switch (step) {
                EventFormStep.data => _data(context, state),
                EventFormStep.sponsors => _sponsors(context, state),
                EventFormStep.invite => _invite(context, state),
              },
              if (state.failure case final failure?) ...[
                clubGap,
                ElsaNotice(
                  message: eventFailureText(s, failure),
                  kind: ElsaNoticeKind.danger,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _data(BuildContext context, EventFormState state) {
    final s = context.strings;
    final bloc = context.read<EventFormBloc>();
    final saving = state.status == EventFormStatus.saving;
    final f = state.fields;
    void edit(EventFields x) => bloc.add(EventFieldsChanged(x));
    String? error(EventField id) => eventFieldError(s, state.errors[id]);
    final dates = state.occurrences(DateTime.now);
    final clubs = context.watch<MyClubsBloc>().state.mine;

    Widget chips<T>(
      String label,
      Map<T, String> options,
      T selected,
      ValueChanged<T> onChanged,
    ) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaFieldLabel(label),
        const SizedBox(height: ElsaSpace.space2),
        Wrap(
          spacing: ElsaSpace.space2,
          runSpacing: ElsaSpace.space2,
          children: [
            for (final e in options.entries)
              ElsaChip(
                label: e.value,
                selected: e.key == selected,
                onSelected: saving ? null : (_) => onChanged(e.key),
              ),
          ],
        ),
      ],
    );

    void addRule() {
      final r = _rule.text.trim();
      if (r.isEmpty || f.rules.length >= EventRules.maxRules) return;
      edit(f.copyWith(rules: [...f.rules, r]));
      _rule.clear();
    }

    return [
      ElsaTextField(
        key: const ValueKey(EventField.name),
        label: s.eventName,
        placeholder: s.eventNameHint,
        controller: _name,
        enabled: !saving,
        textInputAction: TextInputAction.next,
        errorText: error(EventField.name),
        onChanged: (v) => edit(f.copyWith(name: v)),
      ),
      clubGap,
      chips<EventSport>(
        s.eventSport,
        {for (final x in EventSport.values) x: eventSportLabel(s, x)},
        f.sport,
        (x) => edit(f.copyWith(sport: x)),
      ),
      clubGap,
      chips<EventLevel>(
        s.eventLevel,
        {for (final x in EventLevel.values) x: eventLevelLabel(s, x)},
        f.level,
        (x) => edit(f.copyWith(level: x)),
      ),
      clubGap,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ElsaDateField(
              key: const ValueKey(EventField.date),
              controller: _date,
              label: s.eventDateLabel,
              errorText: error(EventField.date),
              firstDate: DateTime.now(),
              onChanged: (v) => edit(f.copyWith(date: v)),
            ),
          ),
          const SizedBox(width: ElsaSpace.space3),
          Expanded(
            child: ElsaTimeField(
              key: const ValueKey(EventField.time),
              controller: _time,
              label: s.eventTimeLabel,
              errorText: error(EventField.time),
              onChanged: (v) => edit(f.copyWith(time: v)),
            ),
          ),
        ],
      ),
      clubGap,
      ElsaTextField(
        key: const ValueKey(EventField.place),
        label: s.eventPlace,
        placeholder: s.eventPlaceHint,
        controller: _place,
        enabled: !saving,
        textInputAction: TextInputAction.next,
        errorText: error(EventField.place),
        onChanged: (v) => edit(f.copyWith(place: v)),
      ),
      clubGap,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ElsaTextField(
              key: const ValueKey(EventField.distance),
              label: s.eventDistanceLabel,
              placeholder: s.eventDistanceHint,
              controller: _distance,
              enabled: !saving,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              errorText: error(EventField.distance),
              onChanged: (v) => edit(f.copyWith(distance: v)),
            ),
          ),
          const SizedBox(width: ElsaSpace.space3),
          Expanded(
            child: ElsaTextField(
              key: const ValueKey(EventField.capacity),
              label: s.eventCapacityField,
              placeholder: s.eventUnlimited,
              controller: _capacity,
              enabled: !saving,
              keyboardType: TextInputType.number,
              errorText: error(EventField.capacity),
              onChanged: (v) => edit(f.copyWith(capacity: v)),
            ),
          ),
        ],
      ),
      clubGap,
      ElsaTextField(
        key: const ValueKey(EventField.description),
        label: s.clubDescription,
        placeholder: s.eventDescriptionHint,
        controller: _description,
        enabled: !saving,
        minLines: 3,
        maxLines: 6,
        keyboardType: TextInputType.multiline,
        errorText: error(EventField.description),
        onChanged: (v) => edit(f.copyWith(description: v)),
      ),
      clubGap,
      ElsaFieldLabel(s.eventRules),
      if (f.rules.isNotEmpty)
        ElsaRulesList(
          rules: f.rules,
          removeLabel: s.eventRemoveRule,
          onRemove: (i) => edit(f.copyWith(rules: [...f.rules]..removeAt(i))),
        ),
      ElsaTextField(
        semanticLabel: s.eventAddRule,
        placeholder: s.eventAddRule,
        controller: _rule,
        enabled: !saving && f.rules.length < EventRules.maxRules,
        textInputAction: TextInputAction.done,
        errorText: error(EventField.rules),
        onSubmitted: (_) => addRule(),
        trailing: ElsaIconButton(
          icon: ElsaIcons.plus,
          semanticLabel: s.eventAddRule,
          onPressed: addRule,
        ),
      ),
      clubGap,
      ElsaSwitch(
        label: s.eventRepeat,
        value: f.repeat,
        onChanged: saving ? null : (v) => edit(f.copyWith(repeat: v)),
      ),
      if (f.repeat) ...[
        const SizedBox(height: ElsaSpace.space2),
        ElsaSelectField<int>(
          label: s.eventRepeatWeeks,
          options: {
            for (var w = 2; w <= EventRecurrence.maxWeeks; w++)
              w: s.eventWeeks(w),
          },
          selected: f.weeks,
          onChanged: (w) => edit(f.copyWith(weeks: w)),
        ),
        if (dates.isNotEmpty) ...[
          const SizedBox(height: ElsaSpace.space2),
          Text(
            s.eventRepeatSummary(dates.length, eventLocal(dates.last)),
            style: context.elsaText.caption,
          ),
        ],
      ],
      clubGap,
      ElsaSwitch(
        label: s.eventPrivate,
        value: f.isPrivate,
        onChanged: saving ? null : (v) => edit(f.copyWith(isPrivate: v)),
      ),
      clubGap,
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ElsaLinkArrow(
          label: s.eventAddPhotos,
          onPressed: () => showElsaToast(context, message: s.comingSoon),
        ),
      ),
      if (clubs.isNotEmpty) ...[
        clubGap,
        ElsaFieldLabel(s.eventAlliesLabel),
        const SizedBox(height: ElsaSpace.space2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ElsaChip(
            label: s.challengeFilterCount(s.eventAlliesLabel, f.allies.length),
            selected: f.allies.isNotEmpty,
            onSelected: (_) async {
              final v = await pickChallengeOptions<String>(
                context,
                title: s.eventAlliesLabel,
                selected: f.allies,
                options: {
                  for (final c in clubs)
                    if (c.id != state.clubId) c.id: c.name,
                },
              );
              if (v != null) edit(f.copyWith(allies: v));
            },
          ),
        ),
      ],
      if (state.viewer.elsaStaff) ..._elsa(context, state),
    ];
  }

  /// DATOS · rol ELSA (EVT-004).
  List<Widget> _elsa(BuildContext context, EventFormState state) {
    final s = context.strings;
    final bloc = context.read<EventFormBloc>();
    final saving = state.status == EventFormStatus.saving;
    final f = state.fields;
    void edit(EventFields x) => bloc.add(EventFieldsChanged(x));
    String? error(EventField id) => eventFieldError(s, state.errors[id]);
    return [
      clubGap,
      ElsaNotice(message: s.eventElsaRole, kind: ElsaNoticeKind.info),
      clubGap,
      ElsaTextField(
        key: const ValueKey(EventField.price),
        label: s.eventPrice,
        placeholder: s.eventPriceHint,
        controller: _price,
        enabled: !saving,
        keyboardType: TextInputType.number,
        errorText: error(EventField.price),
        onChanged: (v) => edit(f.copyWith(price: v)),
      ),
      clubGap,
      ElsaTextField(
        key: const ValueKey(EventField.discount),
        label: s.eventProDiscountLabel,
        placeholder: s.eventProDiscountHint,
        controller: _discount,
        enabled: !saving,
        keyboardType: TextInputType.number,
        errorText: error(EventField.discount),
        onChanged: (v) => edit(f.copyWith(discount: v)),
      ),
      clubGap,
      ElsaTextField(
        key: const ValueKey(EventField.url),
        label: s.eventExternalLink,
        placeholder: 'https://…',
        controller: _url,
        enabled: !saving,
        keyboardType: TextInputType.url,
        errorText: error(EventField.url),
        onChanged: (v) => edit(f.copyWith(url: v)),
      ),
      clubGap,
      ElsaSwitch(
        label: s.eventQrEntry,
        value: f.qrEntry,
        onChanged: saving ? null : (v) => edit(f.copyWith(qrEntry: v)),
      ),
      clubGap,
      ElsaSwitch(
        label: s.eventParticipantsOnly,
        value: f.participantsPrivate,
        onChanged: saving
            ? null
            : (v) => edit(f.copyWith(participantsPrivate: v)),
      ),
    ];
  }

  /// PATROCINIO (EVT-005).
  List<Widget> _sponsors(BuildContext context, EventFormState state) {
    final s = context.strings;
    final bloc = context.read<EventFormBloc>();
    final f = state.fields;
    final full = f.sponsors.length >= EventRules.maxSponsors;
    return [
      Text(s.eventSponsorsTitle, style: context.elsaText.titleMd),
      const SizedBox(height: ElsaSpace.space1),
      Text(
        s.eventSponsorsHint,
        style: context.elsaText.bodySm.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
      clubGap,
      for (final sp in f.sponsors)
        ElsaAthleteRow(
          key: ValueKey(sp.id),
          name: sp.name,
          detail: '',
          action: ElsaTextLink(
            label: s.eventRemoveSponsor,
            onPressed: () => bloc.add(
              EventFieldsChanged(
                f.copyWith(
                  sponsors: [...f.sponsors.where((x) => x.id != sp.id)],
                ),
              ),
            ),
          ),
        ),
      if (state.errors[EventField.sponsors] case final e?) ...[
        ElsaNotice(
          message: eventFieldError(s, e)!,
          kind: ElsaNoticeKind.danger,
        ),
        clubGap,
      ],
      ElsaTextField(
        label: s.eventSponsorName,
        placeholder: s.eventSponsorNameHint,
        controller: _sponsor,
        enabled: !full,
      ),
      const SizedBox(height: ElsaSpace.space2),
      ElsaButton(
        label: s.eventAddSponsor,
        variant: ElsaButtonVariant.secondary,
        icon: ElsaIcons.plus,
        expand: true,
        onPressed: full
            ? null
            : () {
                final name = _sponsor.text.trim();
                if (name.isEmpty) return;
                bloc.add(EventSponsorRequested(name));
              },
      ),
      const SizedBox(height: ElsaSpace.space2),
      Text(
        s.eventSponsorFormats(EventValidators.maxImageBytes ~/ (1024 * 1024)),
        style: context.elsaText.caption,
      ),
    ];
  }

  /// INVITAR (EVT-005).
  List<Widget> _invite(BuildContext context, EventFormState state) {
    final s = context.strings;
    final bloc = context.read<EventFormBloc>();
    final name = state.fields.name.trim();
    return [
      Text(s.eventInviteTitle, style: context.elsaText.titleMd),
      const SizedBox(height: ElsaSpace.space1),
      Text(
        s.eventInviteBody(name),
        style: context.elsaText.bodySm.copyWith(
          color: context.elsaColors.textSecondary,
        ),
      ),
      clubGap,
      ElsaTextField.search(
        controller: _search,
        semanticLabel: s.eventSearchAthlete,
        placeholder: s.eventSearchAthlete,
        onChanged: (v) => bloc.add(EventInviteSearched(v)),
      ),
      clubGap,
      if (state.searching && state.athletes.isEmpty)
        const ClubListSkeleton()
      else if (state.athletes.isEmpty)
        Text(s.eventNoAthletes, style: context.elsaText.bodySm)
      else
        for (final a in state.athletes)
          ElsaCheckbox(
            key: ValueKey(a.id),
            value: state.invited.contains(a.id),
            label: a.name,
            onChanged: (_) => bloc.add(EventInviteToggled(a.id)),
          ),
    ];
  }
}
