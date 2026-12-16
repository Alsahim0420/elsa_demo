import 'event_ticket.dart';

/// Resultado de leer una entrada en la puerta (EVT-026).
enum CheckInOutcome {
  /// «VÁLIDO»: entrada registrada ahora.
  valid,

  /// «YA USADO»: entró antes.
  alreadyUsed,

  /// «NO VÁLIDO»: canceló su inscripción.
  invalid,

  /// «NO ENCONTRADA»: no es de este evento.
  notFound,

  /// «SIN QR»: el evento no usa entrada con QR.
  noQr,
}

/// Una persona inscrita en la lista de la puerta.
class DoorAttendee {
  const DoorAttendee({
    required this.ticketId,
    required this.name,
    this.document = '',
    this.email = '',
    this.method = TicketMethod.free,
    this.status = TicketStatus.valid,
    this.usedAt,
    this.validatedBy,
    this.door,
  });

  final String ticketId;
  final String name;

  /// «CC 1.020.345.678».
  final String document;
  final String email;
  final TicketMethod method;
  final TicketStatus status;
  final DateTime? usedAt;
  final String? validatedBy;
  final String? door;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final digits = q.replaceAll(RegExp(r'\D'), '');
    return name.toLowerCase().contains(q) ||
        email.toLowerCase().contains(q) ||
        (digits.isNotEmpty &&
            document.replaceAll(RegExp(r'\D'), '').contains(digits));
  }

  DoorAttendee checkedIn(DateTime at, String by) => DoorAttendee(
    ticketId: ticketId,
    name: name,
    document: document,
    email: email,
    method: method,
    status: TicketStatus.used,
    usedAt: at,
    validatedBy: by,
    door: door,
  );
}

/// Lista de la puerta: «Ingresaron 23 de 37».
class DoorList {
  const DoorList({
    required this.eventId,
    this.attendees = const [],
    this.offline = false,
  });

  final String eventId;
  final List<DoorAttendee> attendees;

  /// Viene de lo guardado: «Sin señal: validando con la lista guardada».
  final bool offline;

  int get checkedIn =>
      attendees.where((a) => a.status == TicketStatus.used).length;
  int get total =>
      attendees.where((a) => a.status != TicketStatus.voided).length;
}

class CheckInResult {
  const CheckInResult({required this.outcome, this.attendee});

  final CheckInOutcome outcome;
  final DoorAttendee? attendee;
}
