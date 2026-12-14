import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/goal.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/usecases/get_session.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/domain/usecases/get_profile.dart';
import '../entities/social_failure.dart';
import '../entities/social_post.dart';

/// Borrador para publicar. Con el id de una sesión toma sus datos del
/// dominio de objetivos (tiene que estar hecha); con un logro, los que trae;
/// sin nada, es un texto. La visibilidad inicial es la de Privacidad del
/// perfil.
class PreparePost extends UseCase<PostDraft, PostSource> {
  const PreparePost(this._getSession, this._getProfile);
  final GetSession _getSession;
  final GetProfile _getProfile;

  @override
  Future<Result<PostDraft>> call(PostSource params) async {
    final ActivityVisibility visibility;
    switch (await _getProfile(const NoParams())) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        visibility = value.privacy.activities;
    }
    if (params.achievement case final a?) {
      return Ok(
        PostDraft(
          achievementId: a.id,
          sport: a.sport,
          figures: a.figures,
          title: a.title,
          visibility: visibility,
        ),
      );
    }
    final sessionId = params.sessionId;
    if (sessionId == null) return Ok(PostDraft(visibility: visibility));

    switch (await _getSession(sessionId)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: final x):
        if (x.status != SessionStatus.done) {
          return const Err(SocialFailure(SocialFailureType.invalid));
        }
        return Ok(
          PostDraft(
            sessionId: x.id,
            sport: switch (x.sport) {
              GoalSport.cycling => PostSport.cycling,
              GoalSport.running => PostSport.running,
            },
            figures: ActivityFigures(
              distanceKm: x.distanceKm,
              minutes: x.minutes,
              tss: x.tss,
            ),
            title: x.name ?? '',
            visibility: visibility,
          ),
        );
    }
  }
}
