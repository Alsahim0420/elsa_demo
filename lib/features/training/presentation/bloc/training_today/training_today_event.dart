part of 'training_today_bloc.dart';

sealed class TrainingTodayEvent {
  const TrainingTodayEvent();
}

/// Abre Entreno · Hoy.
final class TrainingTodayStarted extends TrainingTodayEvent {
  const TrainingTodayStarted();
}

/// «Reintentar» tras un error.
final class TrainingTodayRetried extends TrainingTodayEvent {
  const TrainingTodayRetried();
}

/// Cambió una sesión del plan (lo lanza el propio bloc).
final class _TodaySessionsChanged extends TrainingTodayEvent {
  const _TodaySessionsChanged(this.session);
  final PlannedSession session;
}

/// Tarjeta visible del carrusel.
final class TrainingCarouselPageChanged extends TrainingTodayEvent {
  const TrainingCarouselPageChanged(this.page);
  final int page;
}

/// Abre o cierra una semana del calendario de carga.
final class TrainingLoadWeekToggled extends TrainingTodayEvent {
  const TrainingLoadWeekToggled(this.weekStart);
  final DateTime weekStart;
}

enum RecoveryField { sleep, restingHr, hrv }

/// Escribe en «Completa tus métricas».
final class TrainingRecoveryFieldChanged extends TrainingTodayEvent {
  const TrainingRecoveryFieldChanged(this.field, this.value);
  final RecoveryField field;
  final String value;
}

/// «Guardar».
final class TrainingRecoverySubmitted extends TrainingTodayEvent {
  const TrainingRecoverySubmitted();
}

/// «No las conozco»: oculta el formulario.
final class TrainingRecoveryDismissed extends TrainingTodayEvent {
  const TrainingRecoveryDismissed();
}
