part of 'discover_bloc.dart';

sealed class DiscoverEvent {
  const DiscoverEvent();
}

final class DiscoverStarted extends DiscoverEvent {
  const DiscoverStarted();
}

final class DiscoverRetried extends DiscoverEvent {
  const DiscoverRetried();
}

final class DiscoverQueryChanged extends DiscoverEvent {
  const DiscoverQueryChanged(this.query);
  final String query;
}

final class _DiscoverChanged extends DiscoverEvent {
  const _DiscoverChanged(this.change);
  final SocialChange change;
}
