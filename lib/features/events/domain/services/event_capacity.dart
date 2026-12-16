import '../../../../core/domain/person_ref.dart';
import '../entities/event.dart';

/// Cupo y lista de espera (propuesta): con el cupo lleno se entra a la
/// lista; al salir alguien inscrito, entra la primera de la lista (FIFO).
abstract final class EventCapacity {
  /// Cupos libres; `null` si son ilimitados.
  static int? spotsLeft(Event e) => e.capacity == null
      ? null
      : (e.capacity! - e.registeredCount).clamp(0, e.capacity!);

  /// Cómo quedo al inscribirme.
  static RegistrationStatus joinStatus(Event e) => e.isPrivate
      ? RegistrationStatus.requested
      : e.isFull
      ? RegistrationStatus.waitlisted
      : RegistrationStatus.registered;

  /// Me inscribo (cambio optimista). [me] se ve en los avatares.
  static Event joined(Event e, PersonRef? me) {
    final status = joinStatus(e);
    return switch (status) {
      RegistrationStatus.registered => e.copyWith(
        registeredCount: e.registeredCount + 1,
        attendees: me == null
            ? e.attendees
            : [me, ...e.attendees.where((p) => p.id != me.id)],
        my: e.my.copyWith(status: status, attendance: EventAttendance.going),
      ),
      RegistrationStatus.waitlisted => e.copyWith(
        waitlistCount: e.waitlistCount + 1,
        my: e.my.copyWith(
          status: status,
          waitlistPosition: e.waitlistCount + 1,
        ),
      ),
      _ => e.copyWith(my: e.my.copyWith(status: status)),
    };
  }

  /// Salgo (cambio optimista). Si dejo un cupo y hay lista, el cupo lo toma
  /// otra persona: el conteo de inscritos no baja.
  static Event left(Event e, PersonRef? me) {
    final was = e.my.status;
    final out = e.my.copyWith(
      status: RegistrationStatus.none,
      waitlistPosition: 0,
      attendance: EventAttendance.unconfirmed,
      ticketId: () => null,
    );
    return switch (was) {
      RegistrationStatus.registered => e.copyWith(
        registeredCount: e.waitlistCount > 0
            ? e.registeredCount
            : (e.registeredCount - 1).clamp(0, 1 << 30),
        waitlistCount: e.waitlistCount > 0 ? e.waitlistCount - 1 : 0,
        attendees: [...e.attendees.where((p) => p.id != me?.id)],
        my: out,
      ),
      RegistrationStatus.waitlisted => e.copyWith(
        waitlistCount: (e.waitlistCount - 1).clamp(0, 1 << 30),
        my: out,
      ),
      _ => e.copyWith(my: out),
    };
  }

  /// La lista tras salir alguien: entra la primera.
  static (List<T> registered, List<T> waitlist) promote<T>(
    List<T> registered,
    List<T> waitlist,
    int? capacity,
  ) {
    final r = [...registered];
    final w = [...waitlist];
    while (w.isNotEmpty && (capacity == null || r.length < capacity)) {
      r.add(w.removeAt(0));
    }
    return (r, w);
  }
}
