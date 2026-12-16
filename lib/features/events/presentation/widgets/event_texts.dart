import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_door.dart';
import '../../domain/entities/event_failure.dart';
import '../../domain/entities/event_payment.dart';
import '../../domain/entities/event_ticket.dart';
import '../../domain/services/event_permissions.dart';
import '../../domain/services/event_rules.dart';
import '../../domain/validators/event_validators.dart';
import '../bloc/event_actions/event_actions_bloc.dart';

String eventSportLabel(AppStrings s, EventSport x) => switch (x) {
  EventSport.cycling => s.eventSportCycling,
  EventSport.running => s.eventSportRunning,
  EventSport.swimming => s.eventSportSwimming,
  EventSport.mtb => s.eventSportMtb,
};

String eventLevelLabel(AppStrings s, EventLevel x) => switch (x) {
  EventLevel.beginner => s.eventLevelBeginner,
  EventLevel.intermediate => s.eventLevelIntermediate,
  EventLevel.advanced => s.eventLevelAdvanced,
};

/// La hora del teléfono (la que se muestra).
DateTime eventLocal(DateTime utc) => utc.toLocal();

/// «dom 29 nov · 6:00 · Avanzado» y, si falta una semana o menos, «· En 3
/// días».
String eventWhen(AppStrings s, Event e, DateTime now) {
  final days = e.daysUntil(now);
  final phase = e.phase(now);
  return [
    s.eventDayTime(eventLocal(e.startsAt)),
    eventLevelLabel(s, e.level),
    if (!e.place.confirmed) s.eventPlacePending,
    if (phase == EventPhase.upcoming && days > 0 && days <= 7)
      s.eventInDays(days),
  ].join(' · ');
}

/// «90 km · 37 inscritos» o «Cupos ilimitados».
String eventFacts(AppStrings s, Event e) => [
  if (e.distanceKm case final km?) s.eventKm(km),
  eventCapacityLabel(s, e),
].join(' · ');

/// «37 / 100 inscritos», «37 inscritos» o «Cupos ilimitados».
String eventCapacityLabel(AppStrings s, Event e) => e.capacity == null
    ? (e.registeredCount == 0
          ? s.eventUnlimited
          : s.eventRegistered(e.registeredCount))
    : s.eventRegisteredOf(e.registeredCount, e.capacity!);

/// Insignias de la tarjeta (EVT-002), de la más importante a la menos.
List<ElsaEventBadge> eventBadges(AppStrings s, Event e, DateTime now) {
  final phase = e.phase(now);
  return [
    if (e.isOfficial) (label: s.eventOfficial, status: ElsaStatus.info),
    switch (phase) {
      EventPhase.cancelled => (
        label: s.eventCancelled,
        status: ElsaStatus.danger,
      ),
      EventPhase.finished => (label: s.eventFinished, status: ElsaStatus.info),
      EventPhase.live => (label: s.eventLive, status: ElsaStatus.success),
      EventPhase.today => (label: s.eventToday, status: ElsaStatus.warning),
      EventPhase.upcoming => null,
    },
    if (phase != EventPhase.cancelled && phase != EventPhase.finished)
      switch (e.my.status) {
        RegistrationStatus.registered => (
          label: s.eventRegisteredBadge,
          status: ElsaStatus.success,
        ),
        RegistrationStatus.waitlisted => (
          label: s.eventWaitlistBadge(e.my.waitlistPosition),
          status: ElsaStatus.warning,
        ),
        RegistrationStatus.requested => (
          label: s.eventRequestedBadge,
          status: ElsaStatus.warning,
        ),
        RegistrationStatus.none when e.isOrganizer => (
          label: s.eventOrganizerBadge,
          status: ElsaStatus.info,
        ),
        RegistrationStatus.none when e.isFull => (
          label: s.eventFull,
          status: ElsaStatus.danger,
        ),
        RegistrationStatus.none => null,
      },
  ].whereType<ElsaEventBadge>().toList();
}

/// Atajo de la tarjeta: «Inscribirme →», «Unirme a la lista →» o «Ver
/// fotos →». `null` si no hay.
String? eventCardAction(AppStrings s, Event e, DateTime now) {
  if (e.isPast(now)) return e.photosUrl == null ? null : s.eventSeePhotos;
  if (EventPermissions.joinBlock(e, now) != null || e.isPrivate) return null;
  if (!e.isFree) return null;
  return e.isFull ? s.eventJoinWaitlist : s.eventJoinShort;
}

/// «NOVIEMBRE 2026 · 2».
String eventMonth(AppStrings s, DateTime local, int count) =>
    s.eventMonthHeader(local, count);

String eventPrice(AppStrings s, int amount) =>
    amount == 0 ? s.eventFree : s.eventMoney(amount);

String? eventFieldError(AppStrings s, EventFieldError? e) => switch (e) {
  null => null,
  EventFieldError.empty => s.validationRequired,
  EventFieldError.tooLong => s.eventTooLong,
  EventFieldError.invalidDate => s.eventInvalidDate,
  EventFieldError.invalidTime => s.eventInvalidTime,
  EventFieldError.pastDate => s.eventPastDate,
  EventFieldError.invalidNumber => s.eventInvalidNumber,
  EventFieldError.tooMany => s.eventTooMany,
  EventFieldError.invalidUrl => s.eventInvalidUrl,
  EventFieldError.imageFormat => s.eventImageFormat,
  EventFieldError.imageSize => s.eventImageSize,
};

String eventNoticeText(AppStrings s, EventNotice n) => switch (n) {
  EventNotice.joined => s.eventJoined,
  EventNotice.waitlisted => s.eventWaitlisted,
  EventNotice.requested => s.eventRequested,
  EventNotice.left => s.eventLeftToast,
  EventNotice.cancelled => s.eventCancelledToast,
  EventNotice.attendeeRegistered => s.eventAttendeeRegistered,
  EventNotice.attendeeRemoved => s.eventAttendeeRemoved,
  EventNotice.activityRecorded => s.eventActivityRecorded,
  EventNotice.calendarAdded => s.eventCalendarAdded,
  EventNotice.reminderSet => s.eventReminderSet,
  EventNotice.offline => s.eventOffline,
  EventNotice.full => s.eventFullToast,
  EventNotice.closed => s.eventClosedToast,
  EventNotice.forbidden => s.eventForbidden,
  EventNotice.missingData => s.eventMissingData,
  EventNotice.invalid => s.eventInvalidAttendee,
  EventNotice.comingSoon => s.comingSoon,
  EventNotice.actionFailed => s.eventActionFailed,
};

bool eventNoticeIsError(EventNotice n) => switch (n) {
  EventNotice.offline ||
  EventNotice.full ||
  EventNotice.closed ||
  EventNotice.forbidden ||
  EventNotice.missingData ||
  EventNotice.invalid ||
  EventNotice.actionFailed => true,
  _ => false,
};

String eventFailureText(AppStrings s, EventFailure f) => switch (f.type) {
  EventFailureType.offline => s.eventOffline,
  EventFailureType.forbidden => s.eventForbidden,
  EventFailureType.closed => s.eventClosedToast,
  EventFailureType.planLimit => s.eventPlanLimit,
  EventFailureType.unavailable => s.comingSoon,
  _ => s.eventSaveFailed,
};

String ticketMethodLabel(AppStrings s, TicketMethod m) => switch (m) {
  TicketMethod.free => s.eventTicketFree,
  TicketMethod.online => s.eventTicketOnline,
  TicketMethod.cash => s.eventTicketCash,
  TicketMethod.courtesy => s.eventTicketCourtesy,
};

String paymentStatusLabel(AppStrings s, PaymentStatus p) => switch (p) {
  PaymentStatus.approved => s.eventPaymentApproved,
  PaymentStatus.pending => s.eventPaymentPending,
  PaymentStatus.expired => s.eventPaymentExpired,
  PaymentStatus.review => s.eventPaymentReview,
};

/// «VÁLIDO», «YA USADO»… (EVT-026).
(String, ElsaStatus) checkInLabel(AppStrings s, CheckInOutcome o) =>
    switch (o) {
      CheckInOutcome.valid => (s.eventCheckValid, ElsaStatus.success),
      CheckInOutcome.alreadyUsed => (s.eventCheckUsed, ElsaStatus.warning),
      CheckInOutcome.invalid => (s.eventCheckInvalid, ElsaStatus.danger),
      CheckInOutcome.notFound => (s.eventCheckNotFound, ElsaStatus.danger),
      CheckInOutcome.noQr => (s.eventCheckNoQr, ElsaStatus.info),
    };

/// Líneas del resultado (EVT-026).
List<String> checkInLines(AppStrings s, CheckInResult r) {
  final a = r.attendee;
  return switch (r.outcome) {
    CheckInOutcome.valid => [
      if (a != null) ticketMethodLabel(s, a.method),
      if (a?.usedAt case final at?) s.eventEntryAt(eventLocal(at)),
    ],
    CheckInOutcome.alreadyUsed => [
      if (a?.usedAt case final at?) s.eventEnteredAt(eventLocal(at)),
      if (a?.validatedBy case final by?) s.eventValidatedBy(by),
      if (a?.door case final d?) s.eventDoor(d),
    ],
    CheckInOutcome.invalid => [s.eventCheckInvalidBody],
    CheckInOutcome.notFound => [s.eventCheckNotFoundBody],
    CheckInOutcome.noQr => [s.eventCheckNoQrBody],
  };
}

/// La puerta abre a las…
DateTime eventDoorOpens(Event e) =>
    eventLocal(e.startsAt.subtract(EventRules.checkInBefore));
