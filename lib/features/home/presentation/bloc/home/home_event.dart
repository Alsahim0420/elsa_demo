part of 'home_bloc.dart';

sealed class HomeEvent {
  const HomeEvent();
}

/// Abre Inicio: carga todo.
final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

/// Deslizar para refrescar (o volver de una pantalla que cambió datos).
final class HomeRefreshed extends HomeEvent {
  const HomeRefreshed();
}

/// La carga va lenta (lo lanza el propio bloc).
final class HomeSlowLoadDetected extends HomeEvent {
  const HomeSlowLoadDetected();
}

/// Cambió una sesión del plan (lo lanza el propio bloc).
final class _HomeSessionsChanged extends HomeEvent {
  const _HomeSessionsChanged(this.session);
  final PlannedSession session;
}

/// «Quiero ser Premium» en el chip del plan.
final class HomePremiumRequested extends HomeEvent {
  const HomePremiumRequested();
}
