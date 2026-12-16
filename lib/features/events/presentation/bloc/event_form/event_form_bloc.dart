import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../clubs/domain/entities/club.dart';
import '../../../../clubs/domain/entities/club_failure.dart';
import '../../../../clubs/domain/usecases/get_club.dart';
import '../../../../social/domain/entities/athlete.dart';
import '../../../../social/domain/usecases/find_athletes.dart';
import '../../../domain/entities/event.dart';
import '../../../domain/entities/event_failure.dart';
import '../../../domain/entities/event_viewer.dart';
import '../../../domain/services/event_permissions.dart';
import '../../../domain/services/event_rules.dart';
import '../../../domain/usecases/device_actions.dart';
import '../../../domain/usecases/get_event.dart';
import '../../../domain/usecases/get_event_viewer.dart';
import '../../../domain/usecases/invite_to_event.dart';
import '../../../domain/usecases/save_event.dart';
import '../../../domain/validators/event_validators.dart';

part 'event_form_event.dart';
part 'event_form_state.dart';

/// «Crear evento» en tres pasos (EVT-005: Datos, Patrocinio, Invitar) con
/// los campos del staff de ELSA (EVT-004), y editar (propuesto). Los
/// errores se ven tras el primer intento.
class EventFormBloc extends Bloc<EventFormEvent, EventFormState> {
  EventFormBloc({
    required this._getEvent,
    required this._getClub,
    required this._getViewer,
    required this._save,
    required this._invite,
    required this._findAthletes,
    required this._pickLogo,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const EventFormState()) {
    on<EventFormStarted>(_onStarted);
    on<EventFieldsChanged>(
      (e, emit) => emit(
        state.copyWith(
          fields: e.fields,
          errors: state.showErrors ? _validate(e.fields) : null,
          failure: () => null,
        ),
      ),
    );
    on<EventStepRequested>(_onStep);
    on<EventSponsorRequested>(_onSponsor);
    on<EventInviteSearched>(_onSearch);
    on<EventInviteToggled>((e, emit) {
      final next = {...state.invited};
      if (!next.remove(e.athleteId)) next.add(e.athleteId);
      emit(state.copyWith(invited: next));
    });
    on<EventFormSubmitted>(_onSubmitted);
  }

  final GetEvent _getEvent;
  final GetClub _getClub;
  final GetEventViewer _getViewer;
  final SaveEvent _save;
  final InviteToEvent _invite;
  final FindAthletes _findAthletes;
  final PickSponsorLogo _pickLogo;
  final DateTime Function() _now;

  /// Hora del teléfono: la del lugar al crear (propuesto).
  int get _offset => _now().timeZoneOffset.inMinutes;

  Future<void> _onStarted(
    EventFormStarted e,
    Emitter<EventFormState> emit,
  ) async {
    emit(EventFormState(clubId: e.clubId));
    final viewer = switch (await _getViewer(const NoParams())) {
      Ok(:final value) => value,
      Err() => const EventViewer(),
    };
    Event? editing;
    if (e.eventId case final id?) {
      switch (await _getEvent(id)) {
        case Ok(:final value):
          editing = value;
        case Err():
          return emit(state.copyWith(status: EventFormStatus.failure));
      }
    }
    final clubId = editing?.club?.id ?? e.clubId;
    final fields = editing == null
        ? const EventFields()
        : EventFields.of(editing);
    emit(
      state.copyWith(
        status: EventFormStatus.editing,
        clubId: clubId,
        editing: () => editing,
        viewer: viewer,
        fields: fields,
        initial: fields,
      ),
    );
    add(const EventInviteSearched(''));
  }

  Map<EventField, EventFieldError> _validate(EventFields f, {bool all = true}) {
    final data = {
      EventField.name: EventValidators.name(f.name),
      EventField.date: EventValidators.date(f.date),
      EventField.time:
          EventValidators.time(f.time) ??
          EventValidators.moment(f.date, f.time, _offset, _now()),
      EventField.place: EventValidators.place(f.place),
      EventField.distance: EventValidators.distance(f.distance),
      EventField.capacity: EventValidators.capacity(f.capacity),
      EventField.description: EventValidators.description(f.description),
      EventField.rules: EventValidators.rules(f.rules),
      if (state.viewer.elsaStaff) ...{
        EventField.price: EventValidators.price(f.price),
        EventField.discount: EventValidators.discount(f.discount),
        EventField.url: EventValidators.url(f.url),
      },
    };
    final sponsors = {
      EventField.sponsors: EventValidators.sponsors(f.sponsors),
    };
    return {
      for (final e in {...data, if (all) ...sponsors}.entries)
        if (e.value != null) e.key: e.value!,
    };
  }

  static const _dataFields = {
    EventField.name,
    EventField.date,
    EventField.time,
    EventField.place,
    EventField.distance,
    EventField.capacity,
    EventField.description,
    EventField.rules,
    EventField.price,
    EventField.discount,
    EventField.url,
  };

  /// «Siguiente» o tocar un paso: para avanzar, lo de antes debe estar bien.
  void _onStep(EventStepRequested e, Emitter<EventFormState> emit) {
    if (e.step.index <= state.step.index) {
      return emit(state.copyWith(step: e.step));
    }
    final errors = _validate(state.fields);
    final blocking = errors.keys.where(
      (k) => _dataFields.contains(k) || e.step == EventFormStep.invite,
    );
    if (blocking.isNotEmpty) {
      return emit(
        state.copyWith(
          showErrors: true,
          errors: errors,
          step: _dataFields.contains(blocking.first)
              ? EventFormStep.data
              : EventFormStep.sponsors,
        ),
      );
    }
    emit(state.copyWith(step: e.step));
  }

  Future<void> _onSponsor(
    EventSponsorRequested e,
    Emitter<EventFormState> emit,
  ) async {
    final f = state.fields;
    if (f.sponsors.length >= EventRules.maxSponsors) return;
    switch (await _pickLogo(const NoParams())) {
      case Ok(:final value):
        emit(
          state.copyWith(
            fields: f.copyWith(
              sponsors: [
                ...f.sponsors,
                EventSponsor(
                  id: 'sp-${f.sponsors.length + 1}',
                  name: e.name,
                  logoUrl: value,
                ),
              ],
            ),
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            sponsorFailure: () => failure is EventFailure ? failure : null,
            sponsorFailedId: state.sponsorFailedId + 1,
          ),
        );
    }
  }

  int _search = 0;

  Future<void> _onSearch(
    EventInviteSearched e,
    Emitter<EventFormState> emit,
  ) async {
    final request = ++_search;
    emit(state.copyWith(query: e.query, searching: true));
    final r = await _findAthletes(e.query);
    if (request != _search) return;
    emit(
      state.copyWith(
        searching: false,
        athletes: switch (r) {
          Ok(:final value) => value,
          Err() => const [],
        },
      ),
    );
  }

  EventDraft _draft(EventFields f) => EventDraft(
    name: f.name.trim(),
    sport: f.sport,
    level: f.level,
    startsAt: EventValidators.startUtc(f.date, f.time, _offset)!,
    place: EventPlace(
      name: f.place.trim(),
      city: f.place.contains(',') ? f.place.split(',').last.trim() : '',
    ),
    distanceKm: EventValidators.parseDistance(f.distance),
    capacity: EventValidators.parseInt(f.capacity),
    description: f.description.trim(),
    rules: f.rules,
    alliedClubIds: [...f.allies],
    recurrence: EventRecurrence(weeks: f.repeat ? f.weeks : 1),
    isPrivate: f.isPrivate,
    price: EventValidators.parseInt(f.price) ?? 0,
    proDiscount: EventValidators.parseInt(f.discount) ?? 0,
    externalUrl: f.url.trim().isEmpty ? null : f.url.trim(),
    qrEntry: f.qrEntry,
    participantsPrivate: f.participantsPrivate,
    sponsors: f.sponsors,
    clubId: state.clubId,
  );

  Future<void> _onSubmitted(
    EventFormSubmitted e,
    Emitter<EventFormState> emit,
  ) async {
    if (state.status != EventFormStatus.editing) return;
    final errors = _validate(state.fields);
    if (errors.isNotEmpty) {
      return emit(
        state.copyWith(
          showErrors: true,
          errors: errors,
          step: errors.keys.any(_dataFields.contains)
              ? EventFormStep.data
              : EventFormStep.sponsors,
        ),
      );
    }
    emit(state.copyWith(status: EventFormStatus.saving, failure: () => null));
    // El club se pide al guardar: el rol pudo cambiar mientras se escribía.
    Club? club;
    if (state.clubId case final id?) {
      switch (await _getClub(id)) {
        case Ok(:final value):
          club = value;
        case Err(:final failure):
          return emit(
            state.copyWith(
              status: EventFormStatus.editing,
              failure: () => EventFailure(switch (failure) {
                ClubFailure(type: ClubFailureType.offline) =>
                  EventFailureType.offline,
                _ => EventFailureType.forbidden,
              }),
            ),
          );
      }
    }
    final r = await _save(
      SaveEventParams(
        _draft(state.fields),
        editing: state.editing,
        club: club,
        viewer: state.viewer,
      ),
    );
    switch (r) {
      case Ok(:final value):
        var inviteFailed = false;
        if (e.invite && state.invited.isNotEmpty) {
          inviteFailed = await _invite(
            InviteToEventParams(value.id, [...state.invited]),
          ) is Err;
        }
        emit(
          state.copyWith(
            status: EventFormStatus.saved,
            saved: () => value,
            inviteFailed: inviteFailed,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: EventFormStatus.editing,
            failure: () => failure is EventFailure
                ? failure
                : const EventFailure(EventFailureType.unknown),
          ),
        );
    }
  }

  /// ¿Puede crear para ese club? (la pantalla oculta el formulario si no).
  static bool allowed(Club? club) => EventPermissions.canCreateFor(club);
}
