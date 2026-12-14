import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/widgets/club_rows.dart';
import '../../domain/entities/challenge.dart';
import '../../domain/entities/challenge_failure.dart';
import '../bloc/challenge_form/challenge_form_bloc.dart';
import '../widgets/challenge_texts.dart';

/// «Crear reto» (CLUB-031) y «Editar reto» (propuesto).
class ChallengeFormPage extends StatelessWidget {
  const ChallengeFormPage({super.key, required this.args});

  final ChallengeFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<ChallengeFormBloc>()
          ..add(ChallengeFormStarted(args.clubId, editing: args.editing)),
    child: _FormView(editing: args.editing),
  );
}

class _FormView extends StatefulWidget {
  const _FormView({required this.editing});

  final Challenge? editing;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  late final ChallengeFields _initial = widget.editing == null
      ? const ChallengeFields()
      : ChallengeFields.of(widget.editing!);
  late final _description = TextEditingController(text: _initial.description);
  late final _range = TextEditingController(text: _initial.range);
  late final _goal = TextEditingController(text: _initial.goal);

  @override
  void dispose() {
    _description.dispose();
    _range.dispose();
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ChallengeFormBloc>();
    final state = context.watch<ChallengeFormBloc>().state;
    final saving = state.status == ChallengeFormStatus.saving;
    final creating = widget.editing == null;
    final f = state.fields;
    void edit(ChallengeFields x) => bloc.add(ChallengeFieldsChanged(x));
    String? error(ChallengeField id) =>
        challengeFieldError(s, state.errors[id]);

    return BlocListener<ChallengeFormBloc, ChallengeFormState>(
      listenWhen: (a, b) =>
          a.status != b.status && b.status == ChallengeFormStatus.saved,
      listener: (context, _) {
        showElsaToast(
          context,
          message: creating ? s.clubChallengeCreated : s.challengeSaved,
        );
        Navigator.of(context).pop();
      },
      child: ElsaUnsavedChangesScope(
        dirty: state.dirty,
        title: s.unsavedTitle,
        message: s.unsavedMessage,
        discardLabel: s.unsavedDiscard,
        keepLabel: s.unsavedKeep,
        child: ElsaPageScaffold(
          title: creating ? s.clubCreateChallenge : s.challengeEdit,
          actions: [
            ElsaButton(
              label: creating ? s.clubCreateSubmit : s.saveChanges,
              expand: true,
              loading: saving,
              onPressed: () => bloc.add(const ChallengeFormSubmitted()),
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.locked) ...[
                ElsaNotice(
                  message: s.challengeEditLocked,
                  kind: ElsaNoticeKind.info,
                ),
                clubGap,
              ],
              ElsaTextField(
                key: const ValueKey(ChallengeField.description),
                label: s.clubDescription,
                placeholder: s.clubChallengeDescriptionHint,
                controller: _description,
                enabled: !saving,
                minLines: 3,
                maxLines: 6,
                keyboardType: TextInputType.multiline,
                errorText: error(ChallengeField.description),
                onChanged: (v) => edit(f.copyWith(description: v)),
              ),
              clubGap,
              ElsaTextField(
                key: const ValueKey(ChallengeField.range),
                label: s.clubRange,
                placeholder: s.clubRangeHint,
                controller: _range,
                enabled: !saving,
                keyboardType: TextInputType.number,
                inputFormatters: const [ElsaDigitsMask.dateRange],
                textInputAction: TextInputAction.next,
                errorText: error(ChallengeField.range),
                onChanged: (v) => edit(f.copyWith(range: v)),
              ),
              clubGap,
              ElsaSegmented<ChallengeMetric>(
                options: challengeFormMetrics(s),
                selected: f.metric,
                semanticLabel: s.clubMetricLabel,
                onChanged: saving || state.locked
                    ? null
                    : (m) => edit(f.copyWith(metric: m)),
              ),
              clubGap,
              ElsaTextField(
                key: const ValueKey(ChallengeField.goal),
                label: s.clubChallengeGoal,
                // La unidad del ejemplo sigue a lo elegido (propuesto).
                placeholder: s.clubGoalHint(
                  hours: f.metric == ChallengeMetric.time,
                  meters: f.metric == ChallengeMetric.elevation,
                ),
                controller: _goal,
                enabled: !saving && !state.locked,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                errorText: error(ChallengeField.goal),
                onChanged: (v) => edit(f.copyWith(goal: v)),
              ),
              if (state.failure case final failure?) ...[
                clubGap,
                ElsaNotice(
                  message: switch (failure.type) {
                    ChallengeFailureType.offline => s.challengeOffline,
                    ChallengeFailureType.forbidden => s.challengeForbidden,
                    ChallengeFailureType.closed => s.challengeOverToast,
                    _ => s.challengeSaveFailed,
                  },
                  kind: ElsaNoticeKind.danger,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
