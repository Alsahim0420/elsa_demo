part of 'discover_bloc.dart';

enum DiscoverStatus { loading, ready, failure }

final class DiscoverState {
  const DiscoverState({
    this.status = DiscoverStatus.loading,
    this.query = '',
    this.athletes = const [],
  });

  final DiscoverStatus status;
  final String query;
  final List<Athlete> athletes;

  bool get searching => query.trim().isNotEmpty;

  DiscoverState copyWith({
    DiscoverStatus? status,
    String? query,
    List<Athlete>? athletes,
  }) => DiscoverState(
    status: status ?? this.status,
    query: query ?? this.query,
    athletes: athletes ?? this.athletes,
  );
}
