part of 'event_detail_bloc.dart';

/// «Info | Participantes» (EVT-010).
enum EventTab { info, participants }

enum EventDetailStatus { loading, ready, failure, gone }

enum EventSectionStatus { idle, loading, ready, failure }

final class EventDetailState {
  const EventDetailState({
    this.status = EventDetailStatus.loading,
    this.eventId = '',
    this.event,
    this.viewer = const EventViewer(),
    this.tab = EventTab.info,
    this.participantsStatus = EventSectionStatus.idle,
    this.participants = const [],
    this.cursor,
    this.more = ClubMore.idle,
  });

  final EventDetailStatus status;
  final String eventId;
  final Event? event;
  final EventViewer viewer;
  final EventTab tab;
  final EventSectionStatus participantsStatus;
  final List<PersonRef> participants;
  final String? cursor;
  final ClubMore more;

  EventDetailState copyWith({
    EventDetailStatus? status,
    Event? event,
    EventViewer? viewer,
    EventTab? tab,
    EventSectionStatus? participantsStatus,
    List<PersonRef>? participants,
    String? Function()? cursor,
    ClubMore? more,
  }) => EventDetailState(
    status: status ?? this.status,
    eventId: eventId,
    event: event ?? this.event,
    viewer: viewer ?? this.viewer,
    tab: tab ?? this.tab,
    participantsStatus: participantsStatus ?? this.participantsStatus,
    participants: participants ?? this.participants,
    cursor: cursor != null ? cursor() : this.cursor,
    more: more ?? this.more,
  );
}
