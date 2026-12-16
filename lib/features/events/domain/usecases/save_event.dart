import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../billing/domain/entities/pro_feature.dart';
import '../../../billing/domain/usecases/billing_usecases.dart';
import '../../../clubs/domain/entities/club.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../entities/event_viewer.dart';
import '../repositories/events_repository.dart';
import '../services/event_permissions.dart';

class SaveEventParams {
  const SaveEventParams(
    this.draft, {
    this.editing,
    this.club,
    this.viewer = const EventViewer(),
  });
  final EventDraft draft;

  /// El evento que se edita; `null` al crear.
  final Event? editing;

  /// El club del evento, si es de uno (sus permisos se piden al guardar).
  final Club? club;
  final EventViewer viewer;
}

/// «Crear evento» (EVT-005) y editar (propuesto). En Freemium hay un
/// máximo de eventos propios por venir (lo dicen los derechos,
/// [ProFeature.events]); el servidor aplica la misma regla.
class SaveEvent extends UseCase<Event, SaveEventParams> {
  SaveEvent(this._repository, this._has, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final EventsRepository _repository;
  final HasEntitlement _has;
  final DateTime Function() _now;

  @override
  Future<Result<Event>> call(SaveEventParams params) async {
    final d = params.draft;
    final editing = params.editing;
    if (!EventPermissions.canCreateFor(params.club) ||
        (d.usesElsaFields &&
            !EventPermissions.canUseElsaFields(params.viewer))) {
      return const Err(EventFailure(EventFailureType.forbidden));
    }
    if (editing != null) {
      if (!EventPermissions.can(editing, EventAction.edit, now: _now())) {
        return const Err(EventFailure(EventFailureType.closed));
      }
      return _repository.update(editing.id, d);
    }
    if (!d.startsAt.isAfter(_now())) {
      return const Err(EventFailure(EventFailureType.invalid));
    }
    // Los del club no cuentan: el límite es de eventos propios.
    if (d.clubId == null) {
      if (_has.limit(ProFeature.events) != null) {
        if (await _repository.countOwnUpcoming() case Ok(:final value)
            when !_has(ProFeature.events, used: value)) {
          return const Err(EventFailure(EventFailureType.planLimit));
        }
      }
    }
    return _repository.create(d);
  }
}
