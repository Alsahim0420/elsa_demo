import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club.dart';
import '../../domain/entities/club_failure.dart';
import '../../domain/validators/club_validators.dart';
import '../bloc/club_form/club_form_bloc.dart';
import '../widgets/club_rows.dart';
import '../widgets/club_texts.dart';

/// Crear o editar un club (propuesto: Penpot solo tiene el botón en el panel
/// de escritorio).
class ClubFormPage extends StatelessWidget {
  const ClubFormPage({super.key, this.args = const ClubFormArgs()});

  final ClubFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ClubFormBloc>()..add(ClubFormStarted(args.clubId)),
    child: const _FormView(),
  );
}

class _FormView extends StatefulWidget {
  const _FormView();

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _city = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _city.dispose();
    super.dispose();
  }

  void _saved(BuildContext context, ClubFormState state) {
    final s = context.strings;
    final nav = Navigator.of(context);
    showElsaToast(
      context,
      message: state.editing ? s.clubSaved : s.clubCreated,
    );
    // El recién creado se abre en lugar del formulario.
    final club = state.club!;
    if (state.editing) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(
        AppRoutes.club,
        arguments: ClubArgs(club.id, name: club.name),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ClubFormBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<ClubFormBloc, ClubFormState>(
          listenWhen: (a, b) =>
              a.status == ClubFormStatus.loading &&
              b.status == ClubFormStatus.editing,
          listener: (_, state) {
            _name.text = state.draft.name;
            _description.text = state.draft.description;
            _city.text = state.draft.city;
          },
        ),
        BlocListener<ClubFormBloc, ClubFormState>(
          listenWhen: (_, b) => b.status == ClubFormStatus.saved,
          listener: _saved,
        ),
        BlocListener<ClubFormBloc, ClubFormState>(
          listenWhen: (a, b) => a.logoFailedId != b.logoFailedId,
          listener: (context, _) => showElsaToast(
            context,
            message: s.comingSoon,
            status: ElsaStatus.info,
          ),
        ),
      ],
      child: BlocBuilder<ClubFormBloc, ClubFormState>(
        builder: (context, state) {
          final draft = state.draft;
          final saving = state.status == ClubFormStatus.saving;
          final ready =
              state.status != ClubFormStatus.loading &&
              state.status != ClubFormStatus.loadFailed;
          void edit(ClubDraft d) => bloc.add(ClubFormChanged(d));
          return ElsaUnsavedChangesScope(
            dirty: state.dirty,
            title: s.unsavedTitle,
            message: s.unsavedMessage,
            discardLabel: s.unsavedDiscard,
            keepLabel: s.unsavedKeep,
            child: ElsaPageScaffold(
              title: state.editing ? s.clubEditTitle : s.clubsCreate,
              actions: [
                if (ready)
                  ElsaButton(
                    label: state.editing ? s.save : s.clubCreateSubmit,
                    expand: true,
                    loading: saving,
                    onPressed: () => bloc.add(const ClubFormSubmitted()),
                  ),
              ],
              body: switch (state.status) {
                ClubFormStatus.loading => const ClubListSkeleton(),
                ClubFormStatus.loadFailed => ClubState.error(
                  title: s.clubErrorTitle,
                  message: s.clubErrorBody,
                  actionLabel: s.retry,
                  onAction: () => bloc.add(ClubFormStarted(state.clubId)),
                ),
                _ => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ElsaClubLogo(
                          name: draft.name,
                          image: clubImage(draft.logoUrl),
                        ),
                        const SizedBox(width: ElsaSpace.space3),
                        Expanded(
                          child: ElsaButton(
                            label: draft.logoUrl == null
                                ? s.clubAddLogo
                                : s.clubChangeLogo,
                            icon: ElsaIcons.image,
                            variant: ElsaButtonVariant.outlineNeutral,
                            onPressed: saving
                                ? null
                                : () => bloc.add(const ClubFormLogoRequested()),
                          ),
                        ),
                      ],
                    ),
                    clubGap,
                    ElsaTextField(
                      label: s.clubName,
                      placeholder: s.clubNameHint,
                      controller: _name,
                      enabled: !saving,
                      textInputAction: TextInputAction.next,
                      errorText: clubFieldError(
                        s,
                        state.nameError,
                        min: ClubValidators.minName,
                        max: ClubValidators.maxName,
                      ),
                      onChanged: (v) => edit(draft.copyWith(name: v)),
                    ),
                    clubGap,
                    ElsaTextField(
                      label: s.clubDescription,
                      placeholder: s.clubDescriptionHint,
                      controller: _description,
                      enabled: !saving,
                      minLines: 3,
                      maxLines: 6,
                      keyboardType: TextInputType.multiline,
                      errorText: clubFieldError(
                        s,
                        state.descriptionError,
                        max: ClubValidators.maxDescription,
                      ),
                      onChanged: (v) => edit(draft.copyWith(description: v)),
                    ),
                    clubGap,
                    ElsaTextField(
                      label: s.clubCity,
                      placeholder: s.clubCityHint,
                      controller: _city,
                      enabled: !saving,
                      textInputAction: TextInputAction.done,
                      errorText: clubFieldError(
                        s,
                        state.cityError,
                        max: ClubValidators.maxPlace,
                      ),
                      onChanged: (v) => edit(draft.copyWith(city: v)),
                    ),
                    clubGap,
                    ElsaFieldLabel(s.clubSportLabel),
                    const SizedBox(height: ElsaSpace.space2),
                    ElsaSegmented<ClubSport>(
                      options: {
                        for (final x in ClubSport.values)
                          x: clubSportLabel(s, x),
                      },
                      selected: draft.sport,
                      semanticLabel: s.clubSportLabel,
                      onChanged: saving
                          ? null
                          : (x) => edit(draft.copyWith(sport: x)),
                    ),
                    clubGap,
                    ElsaFieldLabel(s.clubAccess),
                    const SizedBox(height: ElsaSpace.space2),
                    for (final (v, title, body) in [
                      (
                        ClubVisibility.public,
                        s.clubPublic,
                        s.clubAccessPublicBody,
                      ),
                      (
                        ClubVisibility.private,
                        s.clubPrivate,
                        s.clubAccessPrivateBody,
                      ),
                    ]) ...[
                      ElsaSelectableCard(
                        title: title,
                        body: body,
                        selected: draft.visibility == v,
                        onTap: saving
                            ? null
                            : () => edit(draft.copyWith(visibility: v)),
                      ),
                      const SizedBox(height: ElsaSpace.space2),
                    ],
                    if (state.failure case final failure?) ...[
                      const SizedBox(height: ElsaSpace.space2),
                      ElsaNotice(
                        message: switch (failure.type) {
                          ClubFailureType.nameTaken => s.clubNameTaken,
                          ClubFailureType.offline => s.clubOffline,
                          ClubFailureType.forbidden => s.clubForbidden,
                          _ => s.clubFormFailed,
                        },
                        kind: ElsaNoticeKind.danger,
                      ),
                    ],
                  ],
                ),
              },
            ),
          );
        },
      ),
    );
  }
}
