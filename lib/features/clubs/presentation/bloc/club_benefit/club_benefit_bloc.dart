import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../events/domain/entities/event.dart';
import '../../../../events/domain/usecases/get_club_events.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/usecases/get_club_participation.dart';

part 'club_benefit_event.dart';
part 'club_benefit_state.dart';

/// Mis eventos con el club y el beneficio (CLUB-034). Los eventos a los
/// que fui salen de `features/events`.
class ClubBenefitBloc extends Bloc<ClubBenefitEvent, ClubBenefitState> {
  ClubBenefitBloc({required this._getParticipation, required this._getEvents})
    : super(const ClubBenefitState()) {
    on<ClubBenefitStarted>((e, emit) async {
      emit(const ClubBenefitState());
      final (participation, events) = await (
        _getParticipation(e.clubId),
        _getEvents(ClubEventsQuery(e.clubId, attended: true)),
      ).wait;
      emit(switch ((participation, events)) {
        (Ok(value: final p), Ok(value: final list)) => state.copyWith(
          status: ClubBenefitLoad.ready,
          participation: p,
          events: list,
        ),
        _ => state.copyWith(status: ClubBenefitLoad.failure),
      });
    });
  }

  final GetClubParticipation _getParticipation;
  final GetClubEvents _getEvents;
}
