import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/event_query.dart';
import '../bloc/event_actions/event_actions_bloc.dart';
import '../bloc/events/events_bloc.dart';
import 'events_view.dart';

/// «Eventos» (EVT-002) como pantalla propia.
class EventsPage extends StatelessWidget {
  const EventsPage({
    super.key,
    this.args = const EventsArgs(),
    this.onToggleTheme,
  });

  final EventsArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => sl<EventsBloc>()
          ..add(
            EventsStarted(
              EventFilter(
                scope: args.mine ? EventScope.mine : EventScope.discover,
              ),
            ),
          ),
      ),
      BlocProvider.value(value: sl<EventActionsBloc>()),
    ],
    child: ElsaPageScaffold(
      title: context.strings.eventsTitle,
      onToggleTheme: onToggleTheme,
      scrollable: false,
      body: const EventsView(),
    ),
  );
}

/// «Eventos pasados» (EVT-002): los que terminaron y en los que estuve.
class PastEventsPage extends StatelessWidget {
  const PastEventsPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<EventsBloc>()
              ..add(const EventsStarted(EventFilter(scope: EventScope.past))),
      ),
      BlocProvider.value(value: sl<EventActionsBloc>()),
    ],
    child: ElsaPageScaffold(
      title: context.strings.eventPastTitle,
      onToggleTheme: onToggleTheme,
      scrollable: false,
      body: const EventsView(past: true),
    ),
  );
}
