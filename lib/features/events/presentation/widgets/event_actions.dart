import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../profile/presentation/widgets/profile_texts.dart';
import '../../../social/domain/entities/social_post.dart';
import '../../../social/presentation/widgets/social_dialogs.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_payment.dart';
import '../../domain/entities/event_ticket.dart';
import '../../domain/services/event_rules.dart';
import '../../domain/usecases/join_event.dart';
import '../bloc/event_actions/event_actions_bloc.dart';
import 'event_texts.dart';

/// «¿Cancelar inscripción?» (EVT-011) o salir de la lista de espera.
Future<void> confirmLeaveEvent(BuildContext context, Event e) async {
  final s = context.strings;
  final actions = context.read<EventActionsBloc>();
  final waitlist = e.my.status == RegistrationStatus.waitlisted;
  final ok =
      await showElsaDialog<bool>(
        context: context,
        builder: (dialog) => ElsaDialog(
          title: waitlist ? s.eventLeaveWaitlistTitle : s.eventLeaveTitle,
          message: e.name,
          // Penpot: «Cancelar» es el principal (no hacer nada).
          primaryLabel: s.cancel,
          onPrimary: () => Navigator.of(dialog).pop(false),
          secondaryLabel: s.eventConfirm,
          onSecondary: () => Navigator.of(dialog).pop(true),
        ),
      ) ??
      false;
  if (ok) actions.add(EventLeft(e));
}

/// Cancelar el evento con el motivo (propuesto).
Future<void> confirmCancelEvent(BuildContext context, Event e) async {
  final s = context.strings;
  final actions = context.read<EventActionsBloc>();
  final reason = TextEditingController();
  final ok =
      await showElsaDialog<bool>(
        context: context,
        builder: (dialog) => ElsaDialog(
          title: s.eventCancelTitle,
          message: s.eventCancelBody,
          content: ElsaTextField(
            label: s.eventCancelReason,
            placeholder: s.eventCancelReasonHint,
            controller: reason,
          ),
          primaryLabel: s.eventCancelConfirm,
          onPrimary: () => Navigator.of(dialog).pop(true),
          secondaryLabel: s.eventKeep,
          onSecondary: () => Navigator.of(dialog).pop(false),
        ),
      ) ??
      false;
  if (ok) actions.add(EventCancelRequested(e, reason.text));
  reason.dispose();
}

/// Quitar a un inscrito, ya confirmado (propuesto).
Future<void> confirmRemoveAttendee(
  BuildContext context,
  Event e,
  String personId,
  String name,
) async {
  final s = context.strings;
  final actions = context.read<EventActionsBloc>();
  if (await confirmSocial(
    context,
    title: s.eventRemoveTitle(name),
    message: s.eventRemoveBody,
    confirm: s.eventRemoveConfirm,
  )) {
    actions.add(EventAttendeeRemoved(e, personId));
  }
}

/// Copia el enlace del evento (no hay paquete para compartir fuera).
Future<void> copyEventLink(BuildContext context, Event e) async {
  final s = context.strings;
  await Clipboard.setData(
    ClipboardData(text: 'https://elsa360.com/evento/${e.id}'),
  );
  if (context.mounted) showElsaToast(context, message: s.eventLinkCopied);
}

enum _ShareChoice { feed, link, outside }

/// Compartir (EVT-010): publicar en el feed (respeta la privacidad del
/// perfil al publicar), copiar el enlace o compartir fuera («Muy pronto»).
Future<void> shareEvent(BuildContext context, Event e) async {
  final s = context.strings;
  final actions = context.read<EventActionsBloc>();
  final nav = Navigator.of(context);
  final choice = await showElsaSheet<_ShareChoice>(
    context: context,
    builder: (sheet) => ElsaSheet(
      title: s.eventShare,
      children: [
        ElsaOptionGroup<_ShareChoice>(
          options: {
            _ShareChoice.feed: s.eventShareFeed,
            _ShareChoice.link: s.eventCopyLink,
            _ShareChoice.outside: s.eventShareOutside,
          },
          selected: null,
          semanticLabel: s.eventShare,
          onChanged: (v) => Navigator.of(sheet).pop(v),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  switch (choice) {
    case _ShareChoice.feed:
      await nav.pushNamed(
        AppRoutes.composePost,
        arguments: ComposePostArgs(
          achievement: PostAchievement(
            id: 'event-${e.id}',
            title: e.my.activityRecorded || e.isPast(DateTime.now())
                ? s.eventShareDoneTitle(e.name)
                : s.eventShareTitle(e.name),
            sport: switch (e.sport) {
              EventSport.running => PostSport.running,
              _ => PostSport.cycling,
            },
            figures: ActivityFigures(distanceKm: e.distanceKm),
          ),
        ),
      );
    case _ShareChoice.link:
      await copyEventLink(context, e);
    case _ShareChoice.outside:
      actions.add(EventShareOutsideRequested(e));
    case null:
      break;
  }
}

/// «Confirma tus datos» (EVT-011) antes de inscribirse en un evento
/// oficial. `true` si se puede seguir; «Actualizar datos» abre Datos
/// personales.
Future<bool> confirmEventData(BuildContext context) async {
  final s = context.strings;
  final profile = sl<ProfileRepository>().current;
  final nav = Navigator.of(context);
  final missing = JoinEvent.missingData(profile);
  final d = profile?.personal;
  String or(String v) => v.trim().isEmpty ? s.eventDataMissing : v;
  final go = await showElsaModal<bool>(
    context: context,
    builder: (modal) => ElsaModal(
      title: s.eventConfirmData,
      message: s.eventConfirmDataBody,
      closeLabel: s.close,
      onClose: () => Navigator.of(modal).pop(false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElsaListGroup(
            rows: [
              ElsaListRow(
                label: s.eventDataDocument,
                value: d?.documentType == null
                    ? s.eventDataMissing
                    : '${documentTypeOptions(s)[d!.documentType]} '
                          '${d.documentNumber}',
              ),
              ElsaListRow(
                label: s.eventDataBlood,
                value: d?.bloodType == null
                    ? s.eventDataMissing
                    : bloodTypeOptions(s)[d!.bloodType]!,
              ),
              ElsaListRow(label: s.eventDataPhone, value: or(d?.phone ?? '')),
              ElsaListRow(
                label: s.eventDataEmergency,
                maxLines: 2,
                value: or(
                  [
                    d?.emergencyContact.name ?? '',
                    d?.emergencyContact.phone ?? '',
                  ].where((x) => x.trim().isNotEmpty).join(' · '),
                ),
              ),
            ],
          ),
          if (missing) ...[
            const SizedBox(height: ElsaSpace.space3),
            ElsaNotice(
              message: s.eventMissingData,
              kind: ElsaNoticeKind.warning,
            ),
          ],
        ],
      ),
      actions: [
        if (!missing)
          ElsaButton(
            label: s.eventContinue,
            expand: true,
            onPressed: () => Navigator.of(modal).pop(true),
          ),
        ElsaButton(
          label: s.eventUpdateData,
          variant: missing ? ElsaButtonVariant.primary : ElsaButtonVariant.text,
          expand: true,
          onPressed: () {
            Navigator.of(modal).pop(false);
            nav.pushNamed(AppRoutes.personalData);
          },
        ),
      ],
    ),
  );
  return go ?? false;
}

/// Inscribirse con lo que pide el evento: datos (oficial), pago o nada.
Future<void> joinEvent(
  BuildContext context,
  Event e, {
  required bool premium,
}) async {
  final actions = context.read<EventActionsBloc>();
  if (e.isOfficial && !await confirmEventData(context)) return;
  if (!context.mounted) return;
  if (e.priceFor(premium: premium) > 0) {
    actions.add(EventPayRequested(e));
    await showEventPayment(context, e);
  } else {
    actions.add(EventJoinRequested(e));
  }
}

/// Hoja «Pago del evento» (EVT-008) según cómo quedó.
class EventPaymentSheet extends StatelessWidget {
  const EventPaymentSheet({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final nav = Navigator.of(context);
    final state = context.watch<EventActionsBloc>().state;
    final actions = context.read<EventActionsBloc>();
    void again() => actions.add(EventPayRequested(event));
    final (title, body, retry) = state.paying
        ? (s.eventPayChecking, s.eventPayCheckingBody, null)
        : switch (state.payment) {
            PaymentCheck.approved => (
              s.eventPayApproved,
              s.eventPayApprovedBody,
              null,
            ),
            PaymentCheck.processing => (
              s.eventPayProcessing,
              s.eventPayProcessingBody,
              null,
            ),
            PaymentCheck.incomplete => (
              s.eventPayIncomplete,
              s.eventPayIncompleteBody,
              s.eventPayReopen,
            ),
            PaymentCheck.declined => (
              s.eventPayDeclined,
              s.eventPayDeclinedBody,
              s.eventPayRetry,
            ),
            null => (s.eventPayChecking, s.eventPayCheckingBody, null),
          };
    return ElsaModal(
      title: s.eventPayTitle,
      closeLabel: s.close,
      onClose: nav.pop,
      body: Semantics(
        liveRegion: true,
        child: Column(
          children: [
            if (state.paying) ...[
              const ElsaSkeleton(
                width: ElsaSize.iconXl,
                height: ElsaSize.iconXl,
              ),
              const SizedBox(height: ElsaSpace.space3),
            ],
            Text(title, style: context.elsaText.titleMd),
            const SizedBox(height: ElsaSpace.space2),
            Text(
              body,
              textAlign: TextAlign.center,
              style: context.elsaText.bodySm.copyWith(
                color: context.elsaColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (retry != null)
          ElsaButton(label: retry, expand: true, onPressed: again),
        ElsaButton(
          label: s.close,
          variant: retry == null
              ? ElsaButtonVariant.primary
              : ElsaButtonVariant.text,
          expand: true,
          onPressed: nav.pop,
        ),
      ],
    );
  }
}

/// Abre la hoja del pago mientras se consulta; al cerrarla se olvida.
Future<void> showEventPayment(BuildContext context, Event e) async {
  final actions = context.read<EventActionsBloc>();
  await showElsaModal<void>(
    context: context,
    builder: (_) => BlocProvider.value(
      value: actions,
      child: EventPaymentSheet(event: e),
    ),
  );
  actions.add(const EventPaymentClosed());
}

/// Aviso de las acciones de eventos, esté donde esté la persona (va en el
/// shell y en las pantallas fuera de él).
class EventActionsListener extends StatelessWidget {
  const EventActionsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<EventActionsBloc, EventActionsState>(
        listenWhen: (a, b) => a.noticeId != b.noticeId && b.notice != null,
        listener: (context, state) {
          final n = state.notice!;
          showElsaToast(
            context,
            message: eventNoticeText(context.strings, n),
            status: eventNoticeIsError(n)
                ? ElsaStatus.danger
                : ElsaStatus.success,
          );
        },
        child: child,
      );
}

/// «dom 22 nov · Evento gratis» (EVT-024).
String ticketDetail(AppStrings s, EventTicket t) => [
  s.eventDayTime(eventLocal(t.startsAt)),
  ticketMethodLabel(s, t.method),
].join(' · ');
