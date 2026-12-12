import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/usecases/get_profile.dart';
import '../../../profile/presentation/widgets/profile_texts.dart';
import '../../domain/entities/social_post.dart';
import '../bloc/post_actions/post_actions_bloc.dart';
import '../widgets/social_texts.dart';

/// Abre «¿Quién ve esta actividad?»; `null` si se cancela.
Future<ActivityVisibility?> pickVisibility(
  BuildContext context, {
  required String title,
  required ActivityVisibility selected,
}) async {
  final r = await Navigator.of(context).pushNamed<Object?>(
    AppRoutes.postVisibility,
    arguments: PostVisibilityArgs(title: title, selected: selected),
  );
  return r is ActivityVisibility ? r : null;
}

/// Cambia quién ve una publicación mía.
Future<void> editVisibility(BuildContext context, SocialPost post) async {
  final actions = context.read<PostActionsBloc>();
  final v = await pickVisibility(
    context,
    title: post.title.isEmpty ? post.text : post.title,
    selected: post.visibility,
  );
  if (v != null && v != post.visibility) {
    actions.add(PostVisibilitySaved(post.id, v));
  }
}

/// `FEED-014 · Quién ve esta actividad`. «Guardar» devuelve la opción; la
/// guarda quien la abrió. El menú ⋯ de Penpot ofrece volver a la
/// visibilidad del perfil (propuesto).
class PostVisibilityPage extends StatefulWidget {
  const PostVisibilityPage({super.key, required this.args});

  final PostVisibilityArgs args;

  @override
  State<PostVisibilityPage> createState() => _PostVisibilityPageState();
}

class _PostVisibilityPageState extends State<PostVisibilityPage> {
  late ActivityVisibility _selected = widget.args.selected;

  /// Alto de cada opción en Penpot.
  static const double _optionHeight = 104;

  Future<void> _menu(BuildContext anchor) async {
    final useDefault = await showElsaContextMenu<bool>(
      context: context,
      anchor: anchor,
      items: [
        ElsaContextMenuItem(
          value: true,
          label: context.strings.visibilityUseDefault,
        ),
      ],
    );
    if (useDefault != true) return;
    final profile = await sl<GetProfile>()(const NoParams());
    profile.fold((p) {
      if (mounted) setState(() => _selected = p.privacy.activities);
    }, (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    return ElsaPageScaffold(
      title: s.visibilityTitle,
      trailing: Builder(
        builder: (anchor) => ElsaIconButton(
          icon: ElsaIcons.dotsThreeOutline,
          semanticLabel: s.moreOptions,
          onPressed: () => _menu(anchor),
        ),
      ),
      actions: [
        ElsaButton(
          label: s.save,
          expand: true,
          onPressed: () => nav.pop(_selected),
        ),
        ElsaButton(
          label: s.cancel,
          variant: ElsaButtonVariant.textBrand,
          expand: true,
          onPressed: nav.pop,
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.args.title.isNotEmpty)
            Text(
              widget.args.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.elsaText.bodySmMedium.copyWith(
                color: context.elsaColors.textSecondary,
              ),
            ),
          for (final e in activityVisibilityOptions(s).entries) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaSelectableCard(
              title: e.value,
              body: visibilityBody(s, e.key),
              minHeight: _optionHeight,
              selected: e.key == _selected,
              onTap: () => setState(() => _selected = e.key),
            ),
          ],
        ],
      ),
    );
  }
}
