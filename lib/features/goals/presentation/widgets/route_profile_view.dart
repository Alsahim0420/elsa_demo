import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/race_route.dart';
import 'goals_texts.dart';

/// Perfil de una ruta: «Perfil de la ruta» con la altimetría y el resumen,
/// o «Sin perfil» con el aviso de que el GPX no trae altimetría.
class RouteProfileView extends StatelessWidget {
  const RouteProfileView({super.key, required this.route});

  final RaceRoute route;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    final summary = s.routeSummaryOf(route);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          route.hasProfile ? s.routeProfileTitle : s.routeNoProfile,
          style: t.labelSemibold,
        ),
        const SizedBox(height: ElsaSpace.space2),
        if (route.hasProfile)
          ElsaElevationProfile(
            points: [
              for (final p in route.profile) Offset(p.distanceKm, p.elevationM),
            ],
            semanticLabel: '${s.routeProfileTitle}: $summary',
            startLabel: s.km(0),
            endLabel: s.km(route.distanceKm),
          )
        else
          ElsaNotice(kind: ElsaNoticeKind.info, message: s.gpxNoElevation),
        const SizedBox(height: ElsaSpace.space2),
        Text(summary, style: t.bodySm.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
