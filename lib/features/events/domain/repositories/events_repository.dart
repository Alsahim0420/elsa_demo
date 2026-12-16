import '../../../../core/domain/cursor_page.dart';
import '../../../../core/domain/person_ref.dart';
import '../../../../core/error/result.dart';
import '../entities/event.dart';
import '../entities/event_change.dart';
import '../entities/event_door.dart';
import '../entities/event_payment.dart';
import '../entities/event_query.dart';
import '../entities/event_ticket.dart';
import '../entities/event_viewer.dart';

/// Eventos y salidas. Inscribirse, salir y responder se ven al instante en
/// [changes] y se revierten si fallan.
abstract interface class EventsRepository {
  Stream<EventChange> get changes;

  Future<Result<EventViewer>> getViewer();
  Future<Result<EventPage>> getEvents(EventFilter filter, {String? cursor});
  Future<Result<Event>> getEvent(String id);

  /// Los próximos de un club, del más cercano al más lejano. Con
  /// [attended], los pasados a los que fui.
  Future<Result<List<Event>>> getClubEvents(
    String clubId, {
    bool attended = false,
  });

  /// Cuántos eventos propios tengo por venir (límite Free).
  Future<Result<int>> countOwnUpcoming();

  Future<Result<CursorPage<PersonRef>>> getParticipants(
    String id, {
    String? cursor,
  });

  Future<Result<void>> join(String id);
  Future<Result<void>> leave(String id);
  Future<Result<void>> setAttendance(String id, EventAttendance value);

  /// Pago en línea (EVT-008): abre el cobro y dice cómo quedó.
  Future<Result<PaymentCheck>> pay(String id);

  Future<Result<Event>> create(EventDraft draft);
  Future<Result<Event>> update(String id, EventDraft draft);
  Future<Result<void>> cancel(String id, String reason);
  Future<Result<void>> invite(String id, List<String> personIds);

  /// Rechaza una invitación (desde la bandeja de notificaciones).
  Future<Result<void>> declineInvite(String id);

  Future<Result<EventPayments>> getPayments(String id);
  Future<Result<void>> registerAttendee(String id, AttendeeDraft draft);
  Future<Result<void>> removeAttendee(String id, String personId);
  Future<Result<ReminderStats>> getReminderStats(String id);

  /// Mis entradas. Sin señal devuelve las últimas guardadas.
  Future<Result<TicketBook>> getTickets();

  /// Lista de la puerta. Sin señal devuelve la guardada (con `offline`).
  Future<Result<DoorList>> getDoor(String id);

  /// Valida una entrada por su código (QR) o su id (manual). Sin señal se
  /// valida con la lista guardada y se envía después.
  Future<Result<CheckInResult>> checkIn(String id, String code);

  /// Ya quedó como actividad.
  Future<Result<void>> markRecorded(String id);
}
