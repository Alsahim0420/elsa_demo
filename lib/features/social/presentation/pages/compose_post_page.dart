import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../profile/presentation/widgets/profile_texts.dart';
import '../../domain/validators/social_validators.dart';
import '../bloc/compose_post/compose_post_bloc.dart';
import '../widgets/social_texts.dart';
import 'post_visibility_page.dart';

/// Compartir una sesión hecha o un logro, o publicar un texto (propuesto: Penpot no
/// trae cómo publicar). La visibilidad parte de la del perfil y se cambia en
/// FEED-014.
class ComposePostPage extends StatelessWidget {
  const ComposePostPage({super.key, this.args = const ComposePostArgs()});

  final ComposePostArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<ComposePostBloc>()..add(ComposePostStarted(args.source)),
    child: const _ComposeView(),
  );
}

class _ComposeView extends StatefulWidget {
  const _ComposeView();

  @override
  State<_ComposeView> createState() => _ComposeViewState();
}

class _ComposeViewState extends State<_ComposeView> {
  final _title = TextEditingController();
  final _text = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _visibility(BuildContext context) async {
    final bloc = context.read<ComposePostBloc>();
    final draft = bloc.state.draft;
    FocusScope.of(context).unfocus();
    final v = await pickVisibility(
      context,
      title: draft.title,
      selected: draft.visibility,
    );
    if (v != null && !bloc.isClosed) bloc.add(ComposeVisibilityChanged(v));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ComposePostBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<ComposePostBloc, ComposePostState>(
          listenWhen: (a, b) =>
              a.status == ComposeStatus.loading &&
              b.status == ComposeStatus.editing,
          listener: (_, state) => _title.text = state.draft.title,
        ),
        BlocListener<ComposePostBloc, ComposePostState>(
          listenWhen: (_, b) => b.status == ComposeStatus.sent,
          listener: (context, _) {
            showElsaToast(context, message: s.composePublished);
            Navigator.of(context).pop();
          },
        ),
        BlocListener<ComposePostBloc, ComposePostState>(
          listenWhen: (a, b) => a.photoFailedId != b.photoFailedId,
          listener: (context, _) => showElsaToast(
            context,
            message: s.comingSoon,
            status: ElsaStatus.info,
          ),
        ),
      ],
      child: BlocBuilder<ComposePostBloc, ComposePostState>(
        builder: (context, state) {
          final draft = state.draft;
          final sending = state.status == ComposeStatus.sending;
          final ready =
              state.status != ComposeStatus.loading &&
              state.status != ComposeStatus.loadFailed;
          const gap = SizedBox(height: ElsaSpace.space4);
          return ElsaPageScaffold(
            title: state.source.isText
                ? s.composeTextTitle
                : state.source.achievement != null
                ? s.composeAchievementTitle
                : s.composeActivityTitle,
            actions: [
              if (ready)
                ElsaButton(
                  label: s.composePublish,
                  expand: true,
                  loading: sending,
                  onPressed: () => bloc.add(const ComposePostSubmitted()),
                ),
            ],
            body: switch (state.status) {
              ComposeStatus.loading => const Column(
                children: [ElsaSkeletonListItem(), gap, ElsaSkeletonListItem()],
              ),
              ComposeStatus.loadFailed => ElsaScreenState(
                kind: ElsaScreenStateKind.error,
                icon: ElsaIcons.x,
                title: s.composeLoadError,
                message: s.feedErrorMessage,
                actionLabel: s.retry,
                onAction: () => bloc.add(ComposePostStarted(state.source)),
              ),
              _ => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (draft.hasTitle) ...[
                    ElsaCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ElsaSpace.space4,
                        vertical: ElsaSpace.space3,
                      ),
                      child: Wrap(
                        spacing: ElsaSpace.space6,
                        runSpacing: ElsaSpace.space3,
                        children: figureMetrics(s, draft.figures),
                      ),
                    ),
                    gap,
                    ElsaTextField(
                      label: s.composeNameLabel,
                      placeholder: s.composeNameHint,
                      controller: _title,
                      enabled: !sending,
                      textInputAction: TextInputAction.next,
                      errorText: socialFieldError(
                        s,
                        state.titleError,
                        SocialValidators.maxTitle,
                      ),
                      onChanged: (v) => bloc.add(ComposeTitleChanged(v)),
                    ),
                    gap,
                  ],
                  ElsaTextField(
                    label: draft.hasTitle
                        ? s.composeTextOptional
                        : s.composeTextLabel,
                    placeholder: s.composeTextHint,
                    controller: _text,
                    enabled: !sending,
                    minLines: 4,
                    maxLines: 8,
                    keyboardType: TextInputType.multiline,
                    errorText: socialFieldError(
                      s,
                      state.textError,
                      SocialValidators.maxText,
                    ),
                    onChanged: (v) => bloc.add(ComposeTextChanged(v)),
                  ),
                  gap,
                  ElsaButton(
                    label: s.composeAddPhoto,
                    icon: ElsaIcons.image,
                    variant: ElsaButtonVariant.outlineNeutral,
                    expand: true,
                    onPressed: sending
                        ? null
                        : () => bloc.add(const ComposePhotoRequested()),
                  ),
                  gap,
                  ElsaListGroup(
                    rows: [
                      ElsaListRow(
                        label: s.postVisibility,
                        value: activityVisibilityOptions(s)[draft.visibility]!,
                        onTap: sending ? null : () => _visibility(context),
                      ),
                    ],
                  ),
                  if (state.failure case final failure?) ...[
                    gap,
                    ElsaNotice(
                      message: composeFailure(s, failure),
                      kind: ElsaNoticeKind.danger,
                    ),
                  ],
                ],
              ),
            },
          );
        },
      ),
    );
  }
}
