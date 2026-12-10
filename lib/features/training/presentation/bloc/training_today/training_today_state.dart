part of 'training_today_bloc.dart';

/// Aviso de una vez (toast).
enum TodayNotice { recoverySaved, saveFailed }

final class TrainingTodayState {
  const TrainingTodayState({
    this.status = TrainingStatus.loading,
    this.overview,
    this.loadWeeks = const [],
    this.carouselPage = 0,
    this.expandedWeek,
    this.sleep = '',
    this.restingHr = '',
    this.hrv = '',
    this.showErrors = false,
    this.saving = false,
    this.recoveryDismissed = false,
    this.notice,
  });

  final TrainingStatus status;
  final TodayOverview? overview;
  final List<LoadWeek> loadWeeks;
  final int carouselPage;

  /// Semana abierta del calendario de carga.
  final DateTime? expandedWeek;

  /// Campos de «Completa tus métricas».
  final String sleep;
  final String restingHr;
  final String hrv;
  final bool showErrors;
  final bool saving;
  final bool recoveryDismissed;
  final TodayNotice? notice;

  RecoveryError? get sleepError =>
      showErrors ? RecoveryValidators.sleep(sleep) : null;
  RecoveryError? get restingHrError =>
      showErrors ? RecoveryValidators.restingHr(restingHr) : null;
  RecoveryError? get hrvError =>
      showErrors ? RecoveryValidators.hrv(hrv) : null;

  bool get recoveryValid =>
      RecoveryValidators.sleep(sleep) == null &&
      RecoveryValidators.restingHr(restingHr) == null &&
      RecoveryValidators.hrv(hrv) == null;

  /// Se piden las métricas a mano: sin dispositivo, sin datos y sin
  /// «No las conozco».
  bool get asksRecovery {
    final r = overview?.recovery;
    return r != null && !r.hasDevice && !r.hasData && !recoveryDismissed;
  }

  TrainingTodayState copyWith({
    TrainingStatus? status,
    TodayOverview? Function()? overview,
    List<LoadWeek>? loadWeeks,
    int? carouselPage,
    DateTime? Function()? expandedWeek,
    String? sleep,
    String? restingHr,
    String? hrv,
    bool? showErrors,
    bool? saving,
    bool? recoveryDismissed,
    TodayNotice? Function()? notice,
  }) => TrainingTodayState(
    status: status ?? this.status,
    overview: overview != null ? overview() : this.overview,
    loadWeeks: loadWeeks ?? this.loadWeeks,
    carouselPage: carouselPage ?? this.carouselPage,
    expandedWeek: expandedWeek != null ? expandedWeek() : this.expandedWeek,
    sleep: sleep ?? this.sleep,
    restingHr: restingHr ?? this.restingHr,
    hrv: hrv ?? this.hrv,
    showErrors: showErrors ?? this.showErrors,
    saving: saving ?? this.saving,
    recoveryDismissed: recoveryDismissed ?? this.recoveryDismissed,
    notice: notice != null ? notice() : this.notice,
  );
}
