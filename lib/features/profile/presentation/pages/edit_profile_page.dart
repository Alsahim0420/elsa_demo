import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../billing/presentation/bloc/entitlements/entitlements_bloc.dart';
import '../bloc/account/account_bloc.dart';
import '../bloc/profile_form_status.dart';

/// `PER-006 · Editar perfil`: menú de las pantallas del perfil y, al
/// volver de guardar, «Cambios guardados» o «Tu plan puede necesitar
/// ajuste».
///
/// Propuestos: la fila «Nutrición» y el grupo «Cuenta» (Dispositivos,
/// Términos y Privacidad, Cerrar sesión, Desactivar y Eliminar cuenta).
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<AccountBloc>(),
    child: _EditProfileView(onToggleTheme: onToggleTheme),
  );
}

class _EditProfileView extends StatelessWidget {
  const _EditProfileView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  Future<void> _open(BuildContext context, String route, [Object? args]) async {
    final s = context.strings;
    final result = await Navigator.of(context)
        .pushNamed(route, arguments: args);
    if (!context.mounted || result is! ProfileSaveOutcome) return;
    switch (result) {
      case ProfileSaveOutcome.saved:
        showElsaToast(context, message: s.profileSaved);
      case ProfileSaveOutcome.planMayChange:
        showElsaToast(
          context,
          message: s.profilePlanMayChange,
          status: ElsaStatus.info,
        );
    }
  }

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirm,
    required AccountEvent event,
  }) async {
    final s = context.strings;
    final bloc = context.read<AccountBloc>();
    final ok = await showElsaDialog<bool>(
      context: context,
      builder: (dialog) => ElsaDialog(
        title: title,
        message: message,
        primaryLabel: confirm,
        onPrimary: () => Navigator.of(dialog).pop(true),
        secondaryLabel: s.cancel,
        onSecondary: () => Navigator.of(dialog).pop(false),
      ),
    );
    if (ok ?? false) bloc.add(event);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return BlocListener<AccountBloc, AccountState>(
      listenWhen: (a, b) => a.failureId != b.failureId,
      listener: (context, _) => showElsaToast(
        context,
        message: s.accountActionError,
        status: ElsaStatus.danger,
      ),
      child: ElsaPageScaffold(
        title: s.editProfileTitle,
        onToggleTheme: onToggleTheme,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElsaListGroup(
              rows: [
                ElsaListRow(
                  label: s.personalDataTitle,
                  value: '',
                  onTap: () => _open(context, AppRoutes.personalData),
                ),
                ElsaListRow(
                  label: s.trainingZonesTitle,
                  value: '',
                  onTap: () => _open(context, AppRoutes.trainingZones),
                ),
                ElsaListRow(
                  label: s.preferencesTitle,
                  value: '',
                  onTap: () => _open(context, AppRoutes.preferences),
                ),
                ElsaListRow(
                  label: s.profileNutritionTitle,
                  value: '',
                  onTap: () => _open(context, AppRoutes.nutrition),
                ),
              ],
            ),
            const SizedBox(height: ElsaSpace.space6),
            ElsaListGroup(
              rows: [
                ElsaListRow(
                  label: s.weeklyAvailabilityTitle,
                  value: '',
                  onTap: () => _open(context, AppRoutes.availability),
                ),
                ElsaListRow(
                  label: s.privacyTitle,
                  value: '',
                  onTap: () => _open(context, AppRoutes.privacy),
                ),
              ],
            ),
            const SizedBox(height: ElsaSpace.space6),
            ElsaListGroup(
              title: s.accountTitle,
              rows: [
                // propuesto: entrada a «Mi plan» (Penpot no la trae).
                ElsaListRow(
                  label: s.myPlanEntry,
                  value: context.watch<EntitlementsBloc>().state.pro
                      ? s.tierPro
                      : s.tierFreemium,
                  onTap: () => _open(context, AppRoutes.myPlan),
                ),
                ElsaListRow(
                  label: s.profileDevices,
                  value: '',
                  onTap: () => _open(context, AppRoutes.integrations),
                ),
                ElsaListRow(
                  label: s.termsAndPrivacy,
                  value: '',
                  // Pendiente: falta la URL de Términos y Privacidad.
                  onTap: () => showElsaToast(context, message: s.comingSoon),
                ),
                ElsaListRow(
                  label: s.menuSignOut,
                  value: '',
                  onTap: () => _confirm(
                    context,
                    title: s.signOutTitle,
                    message: s.signOutMessage,
                    confirm: s.signOutConfirm,
                    event: const AccountSignOutRequested(),
                  ),
                ),
                ElsaListRow(
                  label: s.deactivateAccount,
                  value: '',
                  onTap: () => _confirm(
                    context,
                    title: s.deactivateTitle,
                    message: s.deactivateMessage,
                    confirm: s.deactivateConfirm,
                    event: const AccountDeactivateRequested(),
                  ),
                ),
                ElsaListRow(
                  label: s.deleteAccount,
                  value: '',
                  onTap: () => _confirm(
                    context,
                    title: s.deleteTitle,
                    message: s.deleteMessage,
                    confirm: s.deleteConfirm,
                    event: const AccountDeleteRequested(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
