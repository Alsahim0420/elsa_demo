import 'package:app_elsa_360/features/clubs/presentation/bloc/club_search/club_search_bloc.dart'
    show ClubMore;
import 'package:app_elsa_360/features/events/domain/entities/event.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_door.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_payment.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_query.dart';
import 'package:app_elsa_360/features/events/domain/entities/event_ticket.dart';
import 'package:app_elsa_360/features/events/domain/validators/event_validators.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_actions/event_actions_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_check_in/event_check_in_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_detail/event_detail_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/event_form/event_form_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/events/events_bloc.dart';
import 'package:app_elsa_360/features/events/presentation/bloc/tickets/tickets_bloc.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:flutter_test/flutter_test.dart';

import 'events_test_helpers.dart';

/// Datos completos para los eventos oficiales.
const _complete = Profile(
  userId: 'u-laura',
  personal: PersonalData(
    fullName: 'Laura Gómez',
    phone: '+57 300 123 4567',
    documentType: DocumentType.citizenId,
    documentNumber: '1020345678',
    bloodType: BloodType.oPositive,
    emergencyContact: EmergencyContact(
      name: 'Mario Gómez',
      phone: '+57 311 222 3344',
    ),
  ),
);

void main() {
  late EventsWorld w;
  setUp(() => w = EventsWorld());

  Future<EventsState> openList(EventsBloc bloc, [EventFilter? filter]) {
    final done = until(bloc.stream, (s) => s.status != EventsStatus.loading);
    bloc.add(EventsStarted(filter));
    return done;
  }

  Future<EventDetailState> openDetail(EventDetailBloc bloc, String id) {
    final done = until(
      bloc.stream,
      (s) => s.status != EventDetailStatus.loading,
    );
    bloc.add(EventDetailStarted(id));
    return done;
  }

  group('EventsBloc', () {
    test('Descubrir carga, pagina sin repetir y cuenta por deporte', () async {
      final bloc = w.list();
      final s = await openList(bloc);
      expect(s.status, EventsStatus.ready);
      expect(s.all, hasLength(w.remote.pageSize));
      expect(s.sportCounts[EventSport.running], greaterThan(0));
      expect(s.cities, contains('Medellín'));
      final more = until(bloc.stream, (s) => s.all.length > w.remote.pageSize);
      bloc.add(const EventsMoreRequested());
      final next = await more;
      expect({for (final e in next.all) e.id}, hasLength(next.all.length));
    });

    test('filtros: deporte y ciudad; sin resultados está vacío', () async {
      final bloc = w.list();
      await openList(bloc);
      final running = until(
        bloc.stream,
        (s) =>
            s.status == EventsStatus.ready &&
            s.filter.sports.contains(EventSport.running),
      );
      bloc.add(
        const EventsFilterChanged(EventFilter(sports: {EventSport.running})),
      );
      final r = await running;
      expect(r.all.every((e) => e.sport == EventSport.running), isTrue);
      final none = until(
        bloc.stream,
        (s) => s.status == EventsStatus.ready && s.filter.text == 'zzz',
      );
      bloc.add(const EventsFilterChanged(EventFilter(text: 'zzz')));
      expect((await none).all, isEmpty);
    });

    test('Mis eventos: lo que inscribo aparece sin recargar', () async {
      final bloc = w.list();
      final s = await openList(bloc, const EventFilter(scope: EventScope.mine));
      expect(s.all.any((e) => e.id == EventsFake.openId), isFalse);
      await w.event(EventsFake.openId);
      final joined = until(
        bloc.stream,
        (s) => s.visible(testNow).any((e) => e.id == EventsFake.openId),
      );
      await w.repository.join(EventsFake.openId);
      await joined;
    });

    test('error al cargar y al pedir más', () async {
      w.remote.failLoads = true;
      final failed = await openList(w.list());
      expect(failed.status, EventsStatus.failure);
      w.remote
        ..failLoads = false
        ..failMore = true;
      final bloc = w.list();
      await openList(bloc);
      final more = until(bloc.stream, (s) => s.more == ClubMore.failure);
      bloc.add(const EventsMoreRequested());
      await more;
    });
  });

  group('EventDetailBloc', () {
    test('abre el evento y los participantes por páginas', () async {
      final bloc = w.detail();
      final s = await openDetail(bloc, EventsFake.registeredId);
      expect(s.status, EventDetailStatus.ready);
      expect(s.event!.my.isRegistered, isTrue);
      final people = until(
        bloc.stream,
        (s) => s.participantsStatus == EventSectionStatus.ready,
      );
      bloc.add(const EventDetailTabSelected(EventTab.participants));
      expect((await people).participants, isNotEmpty);
    });

    test('un evento que no existe dice que ya no está', () async {
      final s = await openDetail(w.detail(), 'nada');
      expect(s.status, EventDetailStatus.gone);
    });
  });

  group('EventActionsBloc', () {
    test(
      'inscribirme: con cupo, lleno (lista) y privado (solicitud)',
      () async {
        final actions = w.actions();
        final open = await w.event(EventsFake.openId);
        expect(
          (await w.act(actions, EventJoinRequested(open))).notice,
          EventNotice.joined,
        );
        final full = await w.event(EventsFake.fullId);
        expect(
          (await w.act(actions, EventJoinRequested(full))).notice,
          EventNotice.waitlisted,
        );
        final private = await w.event(EventsFake.privateId);
        expect(
          (await w.act(actions, EventJoinRequested(private))).notice,
          EventNotice.requested,
        );
      },
    );

    test('si falla, el detalle vuelve a como estaba y lo avisa', () async {
      final detail = w.detail();
      final s = await openDetail(detail, EventsFake.joinFailsId);
      final before = s.event!.registeredCount;
      final optimistic = until(detail.stream, (s) => s.event!.my.isIn);
      final notice = w.act(w.actions(), EventJoinRequested(s.event!));
      expect((await optimistic).event!.registeredCount, before + 1);
      expect((await notice).notice, EventNotice.actionFailed);
      await EventsWorld.flush();
      expect(detail.state.event!.my.isIn, isFalse);
      expect(detail.state.event!.registeredCount, before);
    });

    test('oficial: sin datos los pide; con datos paga', () async {
      final actions = w.actions();
      final paid = await w.event(EventsFake.paidId);
      expect(
        (await w.act(actions, EventPayRequested(paid))).notice,
        EventNotice.missingData,
      );
      w.profile = _complete;
      final done = until(actions.stream, (s) => s.payment != null);
      actions.add(EventPayRequested(paid));
      final s = await done;
      expect(s.payment, PaymentCheck.approved);
      final mine = await w.event(EventsFake.paidId);
      expect(mine.my.isRegistered, isTrue);
      expect(mine.my.payment, EventPaymentState.none);
    });

    test('pago rechazado: no me inscribe', () async {
      w.profile = _complete;
      final actions = w.actions();
      final e = await w.event(EventsFake.declinedId);
      final done = until(actions.stream, (s) => s.payment != null);
      actions.add(EventPayRequested(e));
      expect((await done).payment, PaymentCheck.declined);
      final after = await w.event(EventsFake.declinedId);
      expect(after.my.isIn, isFalse);
      // El evento muestra que el pago no se aprobó.
      expect(after.my.payment, EventPaymentState.failed);
    });

    test('pago en proceso: no me inscribe y el evento lo muestra', () async {
      w.profile = _complete;
      w.remote.payProcessing = true;
      final actions = w.actions();
      final e = await w.event(EventsFake.paidId);
      final before = e.registeredCount;
      final done = until(actions.stream, (s) => s.payment != null);
      actions.add(EventPayRequested(e));
      expect((await done).payment, PaymentCheck.processing);
      final after = await w.event(EventsFake.paidId);
      expect(after.my.isRegistered, isFalse);
      expect(after.my.payment, EventPaymentState.pending);
      expect(after.registeredCount, before);

      // La pasarela aprueba al reintentar: queda inscrita y sin aviso.
      w.remote.payProcessing = false;
      final approved = until(
        actions.stream,
        (s) => s.payment == PaymentCheck.approved,
      );
      actions.add(EventPayRequested(after));
      await approved;
      final paid = await w.event(EventsFake.paidId);
      expect(paid.my.isRegistered, isTrue);
      expect(paid.my.payment, EventPaymentState.none);
    });

    test('cancelar inscripción y cancelar el evento', () async {
      final actions = w.actions();
      final mine = await w.event(EventsFake.registeredId);
      expect((await w.act(actions, EventLeft(mine))).notice, EventNotice.left);
      final organized = await w.event(EventsFake.organizerId);
      expect(organized.isOrganizer, isTrue);
      expect(
        (await w.act(
          actions,
          EventCancelRequested(organized, 'Por lluvia'),
        )).notice,
        EventNotice.cancelled,
      );
      final after = await w.event(EventsFake.organizerId);
      expect(after.cancelled, isTrue);
      expect(after.cancelledReason, 'Por lluvia');
    });

    test(
      'registrar como actividad, y lo del teléfono dice «Muy pronto»',
      () async {
        final actions = w.actions();
        final past = await w.event(EventsFake.pastId);
        expect(
          (await w.act(actions, EventActivityRecorded(past))).notice,
          EventNotice.activityRecorded,
        );
        expect(
          (await w.act(actions, EventCalendarRequested(past))).notice,
          EventNotice.comingSoon,
        );
      },
    );

    test('sin conexión lo dice', () async {
      final open = await w.event(EventsFake.openId);
      w.remote.offline = true;
      expect(
        (await w.act(w.actions(), EventJoinRequested(open))).notice,
        EventNotice.offline,
      );
    });
  });

  group('EventFormBloc', () {
    Future<EventFormState> start(EventFormBloc bloc, {String? clubId}) {
      final done = until(
        bloc.stream,
        (s) => s.status == EventFormStatus.editing,
      );
      bloc.add(EventFormStarted(clubId: clubId));
      return done;
    }

    test('valida tras el primer intento y crea el evento', () async {
      final bloc = w.form();
      await start(bloc);
      final errors = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const EventFormSubmitted());
      expect(
        (await errors).errors.keys,
        containsAll([
          EventField.name,
          EventField.date,
          EventField.time,
          EventField.place,
        ]),
      );
      final saved = until(
        bloc.stream,
        (s) => s.status == EventFormStatus.saved,
      );
      bloc
        ..add(
          const EventFieldsChanged(
            EventFields(
              name: 'Subida a La Calera',
              date: '20/12/2026',
              time: '06:00',
              place: 'Parque Simón Bolívar, Bogotá',
              distance: '42',
            ),
          ),
        )
        ..add(const EventFormSubmitted(invite: false));
      final s = await saved;
      expect(s.saved!.name, 'Subida a La Calera');
      expect(s.saved!.isOrganizer, isTrue);
    });

    test('fecha pasada, aviso al salir y repetir cada semana', () async {
      final bloc = w.form();
      await start(bloc);
      final past = until(
        bloc.stream,
        (s) => s.errors[EventField.time] == EventFieldError.pastDate,
      );
      bloc
        ..add(
          const EventFieldsChanged(
            EventFields(
              name: 'Rodada',
              date: '01/12/2026',
              time: '06:00',
              place: 'Parque',
            ),
          ),
        )
        ..add(const EventFormSubmitted());
      final s = await past;
      expect(s.dirty, isTrue);
      final weekly = until(bloc.stream, (s) => s.fields.repeat);
      bloc.add(
        EventFieldsChanged(
          s.fields.copyWith(date: '20/12/2026', repeat: true, weeks: 3),
        ),
      );
      expect((await weekly).occurrences(() => testNow), hasLength(3));
    });

    test('del club: solo quien administra', () async {
      final bloc = w.form();
      await start(bloc, clubId: 'c-uci');
      final failed = until(bloc.stream, (s) => s.failure != null);
      bloc
        ..add(
          const EventFieldsChanged(
            EventFields(
              name: 'Rodada UCI',
              date: '20/12/2026',
              time: '06:00',
              place: 'Parque',
            ),
          ),
        )
        ..add(const EventFormSubmitted());
      expect((await failed).status, EventFormStatus.editing);
    });
  });

  group('EventCheckInBloc', () {
    test('elige el evento de hoy, busca y marca el ingreso a mano', () async {
      final bloc = w.door();
      final picking = until(
        bloc.stream,
        (s) => s.status == CheckInStatus.picking,
      );
      bloc.add(const CheckInStarted());
      final s = await picking;
      final live = s.events.firstWhere((e) => e.id == EventsFake.liveId);
      final door = until(bloc.stream, (s) => s.status == CheckInStatus.door);
      bloc.add(CheckInEventPicked(live));
      final d = await door;
      final before = d.door!.checkedIn;
      final valid = d.door!.attendees.firstWhere(
        (a) => a.status == TicketStatus.valid,
      );
      final result = until(bloc.stream, (s) => s.result != null);
      bloc.add(CheckInManualRequested(valid.ticketId));
      final r = await result;
      expect(r.result!.outcome, CheckInOutcome.valid);
      expect(r.door!.checkedIn, before + 1);
    });

    test('código ya usado, cancelado y de otro evento', () async {
      final bloc = w.door();
      final door = until(bloc.stream, (s) => s.status == CheckInStatus.door);
      bloc.add(const CheckInStarted(eventId: EventsFake.liveId));
      await door;
      Future<CheckInOutcome> read(String code) async {
        final r = until(bloc.stream, (s) => s.result != null);
        bloc.add(CheckInManualRequested(code));
        final outcome = (await r).result!.outcome;
        final cleared = until(bloc.stream, (s) => s.result == null);
        bloc.add(const CheckInResultDismissed());
        await cleared;
        return outcome;
      }

      expect(await read('usado'), CheckInOutcome.alreadyUsed);
      expect(await read('cancelado'), CheckInOutcome.invalid);
      expect(await read('otro'), CheckInOutcome.notFound);
    });

    test('la cámara aún no está: lo dice', () async {
      final bloc = w.door();
      final door = until(bloc.stream, (s) => s.status == CheckInStatus.door);
      bloc.add(const CheckInStarted(eventId: EventsFake.liveId));
      await door;
      final soon = until(bloc.stream, (s) => s.scanUnavailableId == 1);
      bloc.add(const CheckInScanRequested());
      await soon;
    });
  });

  group('TicketsBloc', () {
    test('vigentes e historial; sin señal usa lo guardado', () async {
      final bloc = w.tickets();
      final ready = until(bloc.stream, (s) => s.status == TicketsStatus.ready);
      bloc.add(const TicketsStarted());
      final s = await ready;
      expect(s.current, isNotEmpty);
      expect(s.history, isNotEmpty);
      expect(s.offline, isFalse);

      w.remote.offline = true;
      final again = w.tickets();
      final offline = until(again.stream, (s) => s.offline);
      again.add(const TicketsStarted());
      expect((await offline).current, hasLength(s.current.length));
    });
  });
}
