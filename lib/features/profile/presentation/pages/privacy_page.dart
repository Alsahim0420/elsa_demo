import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/profile.dart';
import '../bloc/privacy/privacy_bloc.dart';
import '../bloc/profile_form_status.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-015 · Privacidad` y su variante «Menor de 18».
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<PrivacyBloc>()..add(const PrivacyStarted()),
    child: _PrivacyView(onToggleTheme: onToggleTheme),
  );
}

class _PrivacyView extends StatelessWidget {
  const _PrivacyView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<PrivacyBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<PrivacyBloc, PrivacyState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == ProfileFormStatus.saved,
          listener: (context, _) =>
              popWithOutcome(context, ProfileSaveOutcome.saved),
        ),
        BlocListener<PrivacyBloc, PrivacyState>(
          listenWhen: (a, b) => a.saveFailedId != b.saveFailedId,
          listener: (context, _) => showSaveError(context),
        ),
      ],
      child: BlocBuilder<PrivacyBloc, PrivacyState>(
        builder: (context, state) => ProfileFormScaffold(
          title: s.privacyTitle,
          status: state.status,
          dirty: state.isDirty,
          onToggleTheme: onToggleTheme,
          onRetry: () => bloc.add(const PrivacyStarted()),
          onSave: () => bloc.add(const PrivacySubmitted()),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElsaFieldLabel(s.privacyProfileLabel),
              const ProfileGap(),
              ElsaSegmented(
                options: profileVisibilityOptions(s),
                selected: state.form.profile,
                semanticLabel: s.privacyProfileLabel,
                onChanged: state.isMinor
                    ? null
                    : (ProfileVisibility v) =>
                          bloc.add(PrivacyProfileChanged(v)),
              ),
              if (state.isMinor) ...[
                const ProfileGap(),
                ElsaNotice(
                  message: s.privacyMinorNotice,
                  kind: ElsaNoticeKind.info,
                ),
              ],
              const ProfileGap(large: true),
              ElsaFieldLabel(s.privacyActivitiesLabel),
              const ProfileGap(),
              ElsaSegmented(
                options: activityVisibilityOptions(s),
                selected: state.form.activities,
                semanticLabel: s.privacyActivitiesLabel,
                onChanged: (v) => bloc.add(PrivacyActivitiesChanged(v)),
              ),
              const ProfileGap(large: true),
              ElsaListGroup(
                rows: [
                  ElsaListRow(
                    label: s.mapPrivacyZone,
                    value: state.form.mapPrivacyZone ? s.enabled : s.disabled,
                    // Propuesto: la zona de privacidad aún no se configura.
                    onTap: () => showElsaToast(context, message: s.comingSoon),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
