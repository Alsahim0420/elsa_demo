import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../domain/entities/club_content.dart';
import '../../../domain/usecases/get_club_participation.dart';

part 'club_benefit_event.dart';
part 'club_benefit_state.dart';

/// Mis eventos con el club y el beneficio (CLUB-034).
class ClubBenefitBloc extends Bloc<ClubBenefitEvent, ClubBenefitState> {
  ClubBenefitBloc({required this._getParticipation})
    : super(const ClubBenefitState()) {
    on<ClubBenefitStarted>((e, emit) async {
      emit(const ClubBenefitState());
      emit(switch (await _getParticipation(e.clubId)) {
        Ok(:final value) => state.copyWith(
          status: ClubBenefitLoad.ready,
          participation: value,
        ),
        Err() => state.copyWith(status: ClubBenefitLoad.failure),
      });
    });
  }

  final GetClubParticipation _getParticipation;
}
