part of 'club_detail_bloc.dart';

/// Secciones del club (el chat es otra pantalla, CLUB-029).
enum ClubSection { events, challenges, highlights }

enum ClubSectionStatus { idle, loading, ready, failure }

enum ClubDetailStatus {
  loading,
  ready,
  failure,

  /// Ya no existe.
  gone,

  /// Lo acabo de eliminar: la pantalla se cierra.
  deleted,
}

final class ClubDetailState {
  const ClubDetailState({
    this.status = ClubDetailStatus.loading,
    this.clubId = '',
    this.club,
    this.section = ClubSection.events,
    this.sections = const {},
    this.events = const [],
    this.challenges = const [],
    this.highlights = const [],
    this.cursor,
    this.more = ClubMore.idle,
    this.requests = const [],
  });

  final ClubDetailStatus status;
  final String clubId;
  final Club? club;
  final ClubSection section;
  final Map<ClubSection, ClubSectionStatus> sections;
  final List<ClubEvent> events;
  final List<ClubChallenge> challenges;
  final List<ClubHighlight> highlights;

  /// Página siguiente de destacados.
  final String? cursor;
  final ClubMore more;
  final List<JoinRequest> requests;

  ClubSectionStatus statusOf(ClubSection s) =>
      sections[s] ?? ClubSectionStatus.idle;

  ClubDetailState withStatus(ClubSection s, ClubSectionStatus value) =>
      copyWith(sections: {...sections, s: value});

  ClubDetailState copyWith({
    ClubDetailStatus? status,
    Club? Function()? club,
    ClubSection? section,
    Map<ClubSection, ClubSectionStatus>? sections,
    List<ClubEvent>? events,
    List<ClubChallenge>? challenges,
    List<ClubHighlight>? highlights,
    String? Function()? cursor,
    ClubMore? more,
    List<JoinRequest>? requests,
  }) => ClubDetailState(
    status: status ?? this.status,
    clubId: clubId,
    club: club != null ? club() : this.club,
    section: section ?? this.section,
    sections: sections ?? this.sections,
    events: events ?? this.events,
    challenges: challenges ?? this.challenges,
    highlights: highlights ?? this.highlights,
    cursor: cursor != null ? cursor() : this.cursor,
    more: more ?? this.more,
    requests: requests ?? this.requests,
  );
}
