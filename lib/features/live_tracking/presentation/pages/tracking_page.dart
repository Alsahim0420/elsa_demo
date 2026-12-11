import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/live_tracking.dart';
import '../../domain/validators/tracking_validators.dart';
import '../bloc/tracking/tracking_bloc.dart';

/// `ACT-007 · Compartir mi ubicación` (sin elegir, consentimiento y falta
/// el permiso) y `ACT-008 · Seguimiento activo` (con envío fallido).
class TrackingPage extends StatelessWidget {
  const TrackingPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<TrackingBloc>()..add(const TrackingStarted()),
    child: _TrackingView(onToggleTheme: onToggleTheme),
  );
}

String? _fieldError(AppStrings s, TrackingFieldError? e) => switch (e) {
  TrackingFieldError.phoneInvalid => s.trackingPhoneInvalid,
  TrackingFieldError.noRecipient => s.trackingNoRecipient,
  null => null,
};

class _TrackingView extends StatelessWidget {
  const _TrackingView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  Future<void> _notify(BuildContext context, TrackingState state) async {
    final s = context.strings;
    final bloc = context.read<TrackingBloc>();
    switch (state.notice) {
      case TrackingNotice.alreadyActive:
        // `Modal (SD 11.20)`.
        final replace = await showElsaDialog<bool>(
          context: context,
          builder: (dialog) => ElsaDialog(
            title: s.trackingActiveTitle,
            message: s.trackingActiveMessage,
            primaryLabel: s.trackingCloseFirst,
            onPrimary: () => Navigator.of(dialog).pop(true),
            secondaryLabel: s.cancel,
            onSecondary: () => Navigator.of(dialog).pop(false),
          ),
        );
        if (replace ?? false) bloc.add(const TrackingReplaceConfirmed());
      case TrackingNotice.stopped:
        showElsaToast(context, message: s.trackingStopped);
      case TrackingNotice.startFailed:
        showElsaToast(
          context,
          message: s.trackingStartError,
          status: ElsaStatus.danger,
        );
      case TrackingNotice.stopFailed:
        showElsaToast(
          context,
          message: s.trackingStopError,
          status: ElsaStatus.danger,
        );
      case TrackingNotice.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<TrackingBloc>();
    return BlocConsumer<TrackingBloc, TrackingState>(
      listenWhen: (a, b) => a.noticeId != b.noticeId,
      listener: _notify,
      builder: (context, state) {
        final sharing =
            state.status == TrackingStatus.sharing ||
            state.status == TrackingStatus.stopping;
        return ElsaPageScaffold(
          title: s.shareLocation,
          onToggleTheme: onToggleTheme,
          body: switch (state.status) {
            TrackingStatus.loading => Semantics(
              label: s.loading,
              child: const Column(
                children: [
                  ElsaSkeletonListItem(),
                  SizedBox(height: ElsaSpace.space4),
                  ElsaSkeletonListItem(),
                ],
              ),
            ),
            TrackingStatus.failure => ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: s.devicesErrorTitle,
              message: s.trackingLoadError,
              actionLabel: s.retry,
              onAction: () => bloc.add(const TrackingStarted()),
            ),
            TrackingStatus.permissionMissing => ElsaScreenState(
              kind: ElsaScreenStateKind.noPermission,
              title: s.trackingPermissionTitle,
              message: s.trackingPermissionMessage,
              actionLabel: s.trackingGoToSettings,
              onAction: () => bloc.add(const TrackingSettingsRequested()),
            ),
            _ when sharing => _SharingBody(tracking: state.tracking!),
            _ => _SetupBody(state: state),
          },
          // `CTA fijo inferior (SD 8.2)`.
          actions: switch (state.status) {
            TrackingStatus.setup || TrackingStatus.starting => [
              ElsaButton(
                label: s.trackingAccept,
                expand: true,
                loading: state.status == TrackingStatus.starting,
                onPressed: () => bloc.add(const TrackingAcceptPressed()),
              ),
            ],
            TrackingStatus.sharing || TrackingStatus.stopping => [
              ElsaButton(
                label: s.trackingStop,
                expand: true,
                loading: state.status == TrackingStatus.stopping,
                onPressed: () => bloc.add(const TrackingStopPressed()),
              ),
            ],
            _ => const [],
          },
        );
      },
    );
  }
}

/// ACT-007: contacto, otro número, card para conectar dispositivos y avisos.
class _SetupBody extends StatefulWidget {
  const _SetupBody({required this.state});

  final TrackingState state;

  @override
  State<_SetupBody> createState() => _SetupBodyState();
}

class _SetupBodyState extends State<_SetupBody> {
  late final _other = TextEditingController(text: widget.state.otherNumber);

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final bloc = context.read<TrackingBloc>();
    final state = widget.state;
    final recipientsError = _fieldError(s, state.recipientsError);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // «Fila del contacto».
        for (final c in state.contacts) ...[
          ElsaCheckbox(
            value: state.selected.contains(c.id),
            label: s.contactLine(c.name, TrackingValidators.format(c.phone)),
            hasError: recipientsError != null,
            errorText: c == state.contacts.last ? recipientsError : null,
            onChanged: (_) => bloc.add(TrackingContactToggled(c.id)),
          ),
          const SizedBox(height: ElsaSpace.space3),
        ],
        ElsaTextField(
          label: s.trackingOtherNumber,
          placeholder: s.trackingOtherPlaceholder,
          controller: _other,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumber],
          errorText:
              _fieldError(s, state.phoneError) ??
              (state.contacts.isEmpty ? recipientsError : null),
          onChanged: (v) => bloc.add(TrackingOtherNumberChanged(v)),
        ),
        const SizedBox(height: ElsaSpace.space4),
        // `Card informativa (SD 11.10)` sin cierre.
        ElsaInfoCard(
          title: s.trackingSyncCardTitle,
          actionLabel: s.trackingSyncCardAction,
          onAction: () =>
              Navigator.of(context).pushNamed(AppRoutes.integrations),
        ),
        const SizedBox(height: ElsaSpace.space4),
        if (state.isValid &&
            (state.selected.isNotEmpty || state.otherNumber.trim().isNotEmpty))
          Padding(
            padding: const EdgeInsets.only(bottom: ElsaSpace.space4),
            child: Text(
              s.trackingConsent(
                [for (final c in state.selectedContacts) c.name],
                [
                  if (state.otherNumber.trim().isNotEmpty)
                    TrackingValidators.format(state.otherNumber),
                ],
              ),
              style: t.bodySm,
            ),
          ),
        ElsaNotice(kind: ElsaNoticeKind.info, message: s.trackingDisclaimer),
      ],
    );
  }
}

/// ACT-008: a quién se envía y «Cortar».
class _SharingBody extends StatelessWidget {
  const _SharingBody({required this.tracking});

  final LiveTracking tracking;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final height = tracking.heightM;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(s.trackingSharing, style: t.titleSection),
        ),
        const SizedBox(height: ElsaSpace.space4),
        // `Grupo de lista (SD 11.12)`.
        ElsaListGroup(
          title: s.trackingProfileData,
          rows: [
            for (final r in tracking.recipients)
              ElsaListRow(
                label: r.name ?? s.trackingOtherNumber,
                value: TrackingValidators.format(r.phone),
              ),
            if (height != null)
              ElsaListRow(
                label: s.trackingHeight,
                value: s.trackingHeightValue(height),
              ),
          ],
        ),
        if (tracking.hasFailures) ...[
          const SizedBox(height: ElsaSpace.space4),
          ElsaNotice(
            kind: ElsaNoticeKind.danger,
            message: s.trackingSendFailed,
          ),
        ],
      ],
    );
  }
}
