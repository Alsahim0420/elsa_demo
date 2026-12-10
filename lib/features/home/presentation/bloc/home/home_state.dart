part of 'home_bloc.dart';

enum HomeSectionStatus { loading, ready, failure }

final class HomeState {
  const HomeState({
    this.headerStatus = HomeSectionStatus.loading,
    this.header,
    this.trainingStatus = HomeSectionStatus.loading,
    this.training,
    this.highlightsStatus = HomeSectionStatus.loading,
    this.highlights,
    this.slow = false,
    this.refreshing = false,
  });

  /// Barra superior (chip del plan y notificaciones).
  final HomeSectionStatus headerStatus;
  final HomeHeader? header;

  /// Cuenta regresiva y tarjeta de hoy.
  final HomeSectionStatus trainingStatus;
  final TrainingSnapshot? training;

  /// Próximo evento y «Tu coach dice».
  final HomeSectionStatus highlightsStatus;
  final HomeHighlights? highlights;

  /// La carga pasó del tiempo de espera.
  final bool slow;

  /// Refrescando (deslizar para refrescar).
  final bool refreshing;

  List<HomeSectionStatus> get _sections => [
    headerStatus,
    trainingStatus,
    highlightsStatus,
  ];

  bool get anyLoading => _sections.contains(HomeSectionStatus.loading);
  bool get anyFailure => _sections.contains(HomeSectionStatus.failure);

  /// Las tarjetas aún no tienen nada que mostrar (esqueletos).
  bool get contentLoading =>
      trainingStatus == HomeSectionStatus.loading &&
      highlightsStatus == HomeSectionStatus.loading;

  /// Muestra «¿Problemas al cargar? Desliza para refrescar.».
  bool get showTrouble =>
      !refreshing &&
      ((slow && anyLoading) ||
          trainingStatus == HomeSectionStatus.failure ||
          highlightsStatus == HomeSectionStatus.failure);

  HomeState copyWith({
    HomeSectionStatus? headerStatus,
    HomeHeader? Function()? header,
    HomeSectionStatus? trainingStatus,
    TrainingSnapshot? Function()? training,
    HomeSectionStatus? highlightsStatus,
    HomeHighlights? Function()? highlights,
    bool? slow,
    bool? refreshing,
  }) => HomeState(
    headerStatus: headerStatus ?? this.headerStatus,
    header: header != null ? header() : this.header,
    trainingStatus: trainingStatus ?? this.trainingStatus,
    training: training != null ? training() : this.training,
    highlightsStatus: highlightsStatus ?? this.highlightsStatus,
    highlights: highlights != null ? highlights() : this.highlights,
    slow: slow ?? this.slow,
    refreshing: refreshing ?? this.refreshing,
  );
}
