import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../bloc/profile_form_status.dart';

/// Armazón de los formularios del perfil: `TitleBar` con botón de tema,
/// esqueletos al cargar, error con «Reintentar», CTA fijo «Guardar» y la
/// confirmación al salir con cambios sin guardar.
class ProfileFormScaffold extends StatelessWidget {
  const ProfileFormScaffold({
    super.key,
    required this.title,
    required this.status,
    required this.dirty,
    required this.onSave,
    required this.onRetry,
    required this.child,
    this.saveLabel,
    this.canSave = true,
    this.onToggleTheme,
  });

  final String title;
  final ProfileFormStatus status;
  final bool dirty;
  final VoidCallback onSave;
  final VoidCallback onRetry;

  /// El formulario (cuando ya cargó).
  final Widget child;

  /// «Guardar» por defecto.
  final String? saveLabel;

  /// `false` deshabilita el botón (p. ej. zonas sin editar).
  final bool canSave;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final loaded =
        status != ProfileFormStatus.loading &&
        status != ProfileFormStatus.loadFailed;
    return ElsaUnsavedChangesScope(
      dirty: dirty && status != ProfileFormStatus.saved,
      title: s.unsavedTitle,
      message: s.unsavedMessage,
      discardLabel: s.unsavedDiscard,
      keepLabel: s.unsavedKeep,
      child: ElsaPageScaffold(
        title: title,
        onToggleTheme: onToggleTheme,
        actions: [
          if (loaded)
            ElsaButton(
              label: saveLabel ?? s.save,
              expand: true,
              loading: status == ProfileFormStatus.saving,
              onPressed: canSave && status == ProfileFormStatus.ready
                  ? onSave
                  : null,
            ),
        ],
        body: switch (status) {
          ProfileFormStatus.loading => Semantics(
            label: s.loading,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElsaSkeleton(
                  height: ElsaSize.controlLg,
                  borderRadius: ElsaRadius.mdAll,
                ),
                SizedBox(height: ElsaSpace.space4),
                ElsaSkeleton(
                  height: ElsaSize.controlLg,
                  borderRadius: ElsaRadius.mdAll,
                ),
                SizedBox(height: ElsaSpace.space4),
                ElsaSkeleton(
                  height: ElsaSize.controlLg,
                  borderRadius: ElsaRadius.mdAll,
                ),
              ],
            ),
          ),
          ProfileFormStatus.loadFailed => ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: s.profileErrorTitle,
            message: s.profileLoadError,
            actionLabel: s.retry,
            onAction: onRetry,
          ),
          _ => child,
        },
      ),
    );
  }
}

/// Separación vertical entre campos de un formulario del perfil.
class ProfileGap extends StatelessWidget {
  const ProfileGap({super.key, this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: large ? ElsaSpace.space6 : ElsaSpace.space4);
}

/// Al guardar vuelve con el aviso que corresponde; si falla, lo avisa.
void popWithOutcome(BuildContext context, ProfileSaveOutcome outcome) =>
    Navigator.of(context).pop(outcome);

void showSaveError(BuildContext context) => showElsaToast(
  context,
  message: context.strings.profileSaveError,
  status: ElsaStatus.danger,
);
