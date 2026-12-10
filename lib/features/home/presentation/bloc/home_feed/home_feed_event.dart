part of 'home_feed_bloc.dart';

sealed class HomeFeedEvent {
  const HomeFeedEvent();
}

/// Carga las dos pestañas.
final class HomeFeedStarted extends HomeFeedEvent {
  const HomeFeedStarted();
}

/// Cambia entre «FEED SOCIAL» y «MI FEED».
final class HomeFeedTabChanged extends HomeFeedEvent {
  const HomeFeedTabChanged(this.tab);
  final HomeFeedTab tab;
}

/// «Reintentar» en la pestaña abierta.
final class HomeFeedRetried extends HomeFeedEvent {
  const HomeFeedRetried();
}

/// Cambió una sesión del plan: «MI FEED» se actualiza (lo lanza el bloc).
final class _FeedSessionsChanged extends HomeFeedEvent {
  const _FeedSessionsChanged(this.session);
  final PlannedSession session;
}

/// Deslizar para refrescar.
final class HomeFeedRefreshed extends HomeFeedEvent {
  const HomeFeedRefreshed();
}
