import 'event_ticket.dart';

/// Estado de un pago en la lista del organizador (EVT-014).
enum PaymentStatus { approved, pending, expired, review }

/// Lo que responde la pasarela al volver (EVT-008).
enum PaymentCheck {
  /// «¡Pago aprobado!»: ya está inscrita.
  approved,

  /// «Tu pago está en proceso»: se inscribe cuando se apruebe.
  processing,

  /// «Completa tu pago»: cerró la pasarela sin pagar; el cupo sigue
  /// reservado unos minutos.
  incomplete,

  /// «El pago no fue aprobado»: no se cobró nada.
  declined,
}

class EventPaymentRow {
  const EventPaymentRow({
    required this.id,
    required this.name,
    required this.status,
    required this.method,
    this.amount = 0,
    this.registeredBy,
    this.proDiscount = 0,
  });

  final String id;
  final String name;
  final PaymentStatus status;
  final TicketMethod method;
  final int amount;

  /// Quien la inscribió a mano (EVT-015).
  final String? registeredBy;

  /// «Descuento Pro: $ 12.750».
  final int proDiscount;
}

/// «12 aprobados · $ 1.020.000 · 2 pendientes · 0 en revisión».
class EventPayments {
  const EventPayments({
    this.approved = 0,
    this.total = 0,
    this.pending = 0,
    this.review = 0,
    this.rows = const [],
  });

  final int approved;
  final int total;
  final int pending;
  final int review;
  final List<EventPaymentRow> rows;
}

/// «Inscribir asistente» (EVT-015): pagó en efectivo o es cortesía.
class AttendeeDraft {
  const AttendeeDraft({
    required this.contact,
    this.name = '',
    this.method = TicketMethod.cash,
  });

  /// Nombre de alguien con cuenta, o un correo.
  final String contact;
  final String name;
  final TicketMethod method;
}

/// Recordatorios enviados (EVT-016).
class ReminderStats {
  const ReminderStats({this.sent = 0, this.openedPercent = 0, this.failed = 0});

  final int sent;
  final int openedPercent;
  final int failed;
}
