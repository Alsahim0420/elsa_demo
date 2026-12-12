import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/club_content.dart';
import '../../domain/services/club_permissions.dart';
import '../bloc/club_actions/club_actions_bloc.dart';
import '../bloc/club_event/club_event_bloc.dart';
import '../widgets/club_item_body.dart';
import '../widgets/club_rows.dart';

/// Evento del club (CLUB-024), con «Voy | No voy» para los miembros.
class ClubEventPage extends StatelessWidget {
  const ClubEventPage({super.key, required this.args, this.onToggleTheme});

  final ClubEventArgs args;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        sl<ClubEventDetailBloc>()..add(ClubEventDetailStarted(args.eventId)),
    child: BlocBuilder<ClubEventDetailBloc, ClubEventDetailState>(
      builder: (context, state) {
        final s = context.strings;
        final e = state.event;
        return ElsaPageScaffold(
          title: s.clubEventTitle,
          onToggleTheme: onToggleTheme,
          body: ClubItemBody(
            status: state.status,
            onRetry: () => context.read<ClubEventDetailBloc>().add(
              ClubEventDetailStarted(args.eventId),
            ),
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(e!.name, style: context.elsaText.titleSection),
                ),
                clubGap,
                ElsaFactLine(
                  icon: ElsaIcons.calendarDots,
                  text: s.clubEventMoment(e.startsAt),
                ),
                const SizedBox(height: ElsaSpace.space2),
                ElsaFactLine(icon: ElsaIcons.mapPin, text: e.place),
                clubGap,
                if (e.description.isNotEmpty) ...[
                  Text(e.description, style: context.elsaText.bodySm),
                  clubGap,
                ],
                if (e.attendeeCount > 0) ...[
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ElsaAvatarStack(
                      names: [for (final p in e.attendees) p.name],
                      total: e.attendeeCount,
                    ),
                  ),
                  clubGap,
                ],
                if (e.isOver(DateTime.now()))
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ElsaBadge(
                      label: s.clubFinished,
                      status: ElsaStatus.info,
                    ),
                  )
                else if (ClubPermissions.can(
                  state.club!,
                  ClubAction.participate,
                ))
                  ElsaSegmented<ClubAttendance>(
                    options: {
                      ClubAttendance.going: s.clubGoing,
                      ClubAttendance.notGoing: s.clubNotGoing,
                    },
                    selected: e.attendance,
                    semanticLabel: s.clubAttendance,
                    onChanged: (v) =>
                        sl<ClubActionsBloc>().add(ClubEventAnswered(e, v)),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
