import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../goals/domain/entities/session.dart';
import '../../../goals/domain/entities/subscription.dart';
import '../../../goals/domain/usecases/get_session.dart';
import '../../../goals/domain/usecases/get_subscription_tier.dart';
import '../../../goals/domain/usecases/get_week_sessions.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../entities/coach_agent.dart';
import '../entities/coach_context.dart';

/// Arma el contexto del coach con los dominios de perfil y plan: nombre,
/// Premium y la sesión en juego (la abierta en `/sesion`, o la de hoy, o la
/// siguiente planeada de la semana).
class ReadCoachContext {
  ReadCoachContext(
    this._profile,
    this._tier,
    this._session,
    this._week, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final ProfileRepository _profile;
  final GetSubscriptionTier _tier;
  final GetSession _session;
  final GetWeekSessions _week;
  final DateTime Function() _now;

  Future<CoachContext> call(CoachOrigin origin, String? sessionId) async {
    final (tier, session) = await (
      _tier(const NoParams()),
      _pickSession(sessionId),
    ).wait;
    final name = _profile.current?.firstName;
    return CoachContext(
      origin: origin,
      premium:
          tier is Ok<SubscriptionTier> &&
          tier.value == SubscriptionTier.premium,
      firstName: name == null || name.isEmpty ? null : name,
      session: session == null
          ? null
          : CoachSessionSnapshot(
              id: session.id,
              date: session.date,
              minutes: session.minutes,
              tss: session.tss,
              name: session.name,
            ),
    );
  }

  Future<PlannedSession?> _pickSession(String? id) async {
    if (id != null) {
      return switch (await _session(id)) {
        Ok(:final value) => value,
        Err() => null,
      };
    }
    final week = switch (await _week(const NoParams())) {
      Ok(:final value) => value,
      Err() => const <PlannedSession>[],
    };
    final n = _now();
    final today = DateTime(n.year, n.month, n.day);
    final planned =
        week
            .where(
              (s) =>
                  s.status == SessionStatus.planned && !s.date.isBefore(today),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return planned.firstOrNull;
  }
}
