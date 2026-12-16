import '../../../../core/domain/person_ref.dart';
import '../../domain/entities/event.dart';
import '../../domain/entities/event_payment.dart';
import '../models/event_models.dart';

/// Servidor de eventos (contrato en docs/arquitectura.md · «Eventos»).
/// Lanza `EventsException`. La persona viaja solo para el simulador: el
/// backend la toma de la sesión.
abstract interface class EventsRemoteDataSource {
  Future<EventViewerModel> fetchViewer();
  Future<EventPageModel> fetchEvents(EventQueryModel query, PersonRef me);
  Future<EventModel> fetchEvent(String id, PersonRef me);
  Future<List<EventModel>> fetchClubEvents(
    String clubId,
    PersonRef me, {
    bool attended = false,
  });
  Future<int> countOwnUpcoming(PersonRef me);
  Future<ParticipantsPageModel> fetchParticipants(String id, {String? cursor});

  /// Devuelve el evento al día: inscrita, en espera o pendiente.
  Future<EventModel> join(String id, PersonRef me);
  Future<EventModel> leave(String id, PersonRef me);
  Future<EventModel> setAttendance(
    String id,
    EventAttendance value,
    PersonRef me,
  );
  Future<PaymentCheck> pay(String id, PersonRef me);

  Future<EventModel> create(EventRequestModel request, PersonRef me);
  Future<EventModel> update(String id, EventRequestModel request, PersonRef me);
  Future<EventModel> cancel(String id, String reason, PersonRef me);
  Future<void> invite(String id, List<String> personIds);
  Future<void> declineInvite(String id, PersonRef me);

  Future<EventPaymentsModel> fetchPayments(String id);
  Future<void> registerAttendee(String id, AttendeeRequestModel request);
  Future<void> removeAttendee(String id, String personId);
  Future<ReminderStatsModel> fetchReminderStats(String id);

  Future<List<EventTicketModel>> fetchTickets(PersonRef me);
  Future<DoorListModel> fetchDoor(String id);
  Future<CheckInResultModel> checkIn(String id, String code, PersonRef me);
  Future<EventModel> markRecorded(String id, PersonRef me);
}
