/// Cómo se consiguió la entrada (EVT-014 y 024).
enum TicketMethod { free, online, cash, courtesy }

/// `used`: ya entró; `void`: canceló o se canceló el evento.
enum TicketStatus { valid, used, voided }

/// Entrada con QR (EVT-024 · «Mis QRs»). Se guarda en el teléfono para
/// mostrarla sin señal.
class EventTicket {
  const EventTicket({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.startsAt,
    required this.code,
    this.utcOffsetMinutes = -300,
    this.method = TicketMethod.free,
    this.status = TicketStatus.valid,
    this.usedAt,
    this.eventCancelled = false,
  });

  final String id;
  final String eventId;
  final String eventName;

  /// En UTC.
  final DateTime startsAt;
  final int utcOffsetMinutes;

  /// Lo que lleva el QR.
  final String code;
  final TicketMethod method;
  final TicketStatus status;
  final DateTime? usedAt;
  final bool eventCancelled;

  /// «Vigentes»: sin usar y de un evento que no ha terminado.
  bool isCurrent(DateTime now) =>
      status == TicketStatus.valid &&
      startsAt.add(const Duration(hours: 4)).isAfter(now);
}

/// Mis entradas. [offline]: vienen de lo guardado en el teléfono («Sin
/// conexión: tus entradas siguen disponibles…»).
class TicketBook {
  const TicketBook({this.tickets = const [], this.offline = false});

  final List<EventTicket> tickets;
  final bool offline;
}
