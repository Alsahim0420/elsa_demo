import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/entities/profile.dart';
import '../entities/event.dart';
import '../entities/event_failure.dart';
import '../repositories/events_repository.dart';
import '../services/event_permissions.dart';

/// «Unirse al Evento», «Inscribirme gratis» y «Solicitar inscripción». Con
/// el cupo lleno entra a la lista de espera. Los oficiales piden los datos
/// del perfil al día (EVT-011). Lo que se sabe que no se puede no se envía.
class JoinEvent extends UseCase<void, Event> {
  JoinEvent(this._repository, this._profile, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  final EventsRepository _repository;
  final Profile? Function() _profile;
  final DateTime Function() _now;

  /// Lo que falta para un evento oficial.
  static bool missingData(Profile? p) {
    final d = p?.personal;
    return d == null ||
        d.documentType == null ||
        d.documentNumber.trim().isEmpty ||
        d.bloodType == null ||
        d.phone.trim().isEmpty ||
        d.emergencyContact.name.trim().isEmpty ||
        d.emergencyContact.phone.trim().isEmpty;
  }

  @override
  Future<Result<void>> call(Event params) async {
    switch (EventPermissions.joinBlock(params, _now())) {
      case JoinBlock.alreadyIn:
        return const Ok(null);
      case JoinBlock.cancelled || JoinBlock.closed:
        return const Err(EventFailure(EventFailureType.closed));
      case JoinBlock.organizer || JoinBlock.external:
        return const Err(EventFailure(EventFailureType.forbidden));
      case null:
        break;
    }
    if (params.isOfficial && missingData(_profile())) {
      return const Err(EventFailure(EventFailureType.missingData));
    }
    return _repository.join(params.id);
  }
}
