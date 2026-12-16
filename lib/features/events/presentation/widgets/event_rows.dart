import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/event.dart';
import '../../domain/services/event_rules.dart';
import '../bloc/event_actions/event_actions_bloc.dart';
import 'event_texts.dart';

void openEvent(BuildContext context, Event e) =>
    Navigator.of(context)
        .pushNamed(AppRoutes.event, arguments: EventArgs(e.id));

/// Tarjeta de un evento (EVT-002) a partir de la entidad. El atajo
/// «Inscribirme →» inscribe sin abrir el detalle.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.now});

  final Event event;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final e = event;
    final action = eventCardAction(s, e, now);
    final phase = e.phase(now);
    return ElsaEventCard(
      title: e.name,
      when: eventWhen(s, e, now),
      badges: eventBadges(s, e, now),
      facts: eventFacts(s, e),
      muted: phase == EventPhase.cancelled || phase == EventPhase.finished,
      actionLabel: action,
      onAction: action == null
          ? null
          : () {
              if (e.isPast(now)) {
                context.read<EventActionsBloc>().add(
                  EventLinkRequested(e.photosUrl!),
                );
              } else {
                context.read<EventActionsBloc>().add(EventJoinRequested(e));
              }
            },
      onTap: () => openEvent(context, e),
    );
  }
}

/// Fila corta de un evento (club, beneficio): «dom 13 dic · Parque Simón
/// Bolívar».
class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return ElsaMediaListItem(
      title: event.name,
      titleMaxLines: 3,
      date: s.eventRow(
        eventLocal(event.startsAt),
        event.place.confirmed ? event.place.name : s.eventPlacePending,
      ),
      onTap: () => openEvent(context, event),
    );
  }
}

/// Eventos agrupados por mes de inicio (hora del teléfono), en el orden en
/// que llegan.
List<(DateTime month, List<Event> events)> eventsByMonth(List<Event> all) {
  final groups = <(DateTime, List<Event>)>[];
  for (final e in all) {
    final l = eventLocal(e.startsAt);
    final m = DateTime(l.year, l.month);
    if (groups.isNotEmpty && groups.last.$1 == m) {
      groups.last.$2.add(e);
    } else {
      groups.add((m, [e]));
    }
  }
  return groups;
}
