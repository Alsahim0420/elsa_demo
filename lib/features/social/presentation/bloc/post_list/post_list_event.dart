part of 'post_list_bloc.dart';

sealed class PostListEvent {
  const PostListEvent();
}

final class PostListStarted extends PostListEvent {
  const PostListStarted();
}

/// «Reintentar» cuando falló la primera carga.
final class PostListRetried extends PostListEvent {
  const PostListRetried();
}

/// Deslizar para refrescar: vuelve al principio sin borrar lo que se ve.
final class PostListRefreshed extends PostListEvent {
  const PostListRefreshed();
}

/// Se llegó al final de la lista, o «Reintentar» ahí.
final class PostListMoreRequested extends PostListEvent {
  const PostListMoreRequested();
}

/// Chips Todos · Mis clubes · Ciclismo · Running.
final class PostListFilterChanged extends PostListEvent {
  const PostListFilterChanged(this.filter);
  final FeedFilter filter;
}

final class _PostListChanged extends PostListEvent {
  const _PostListChanged(this.change);
  final SocialChange change;
}
