import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../club_elsa/presentation/widgets/club_elsa_summary_card.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import '../../../clubs/presentation/widgets/club_actions.dart';
import '../../../clubs/presentation/widgets/club_texts.dart';
import '../../../onboarding/presentation/bloc/getting_started/getting_started_bloc.dart';
import '../../../onboarding/presentation/widgets/getting_started_section.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/profile_summary.dart';
import '../bloc/profile/profile_bloc.dart';
import '../widgets/profile_texts.dart';

/// `PER-004/005 · Mi Perfil` (pestaña Perfil de Inicio), con sus variantes
/// «Sin actividades», «Sin Strava» y «Zonas con 90 días».
///
/// Necesita [ProfileBloc], [MyClubsBloc] y [GettingStartedBloc] arriba (los da
/// `HomeShellPage`). «Mis objetivos» y «Mi plan» se ven con esqueletos,
/// como en Penpot.
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key, required this.onReopened, this.onOpenClub});

  /// Al reabrir «Primeros pasos» se vuelve a Inicio.
  final VoidCallback onReopened;

  /// Tarjeta del Club ELSA: abre la pestaña Club.
  final VoidCallback? onOpenClub;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final state = context.watch<ProfileBloc>().state;
    final profile = state.profile;
    return switch (state.status) {
      ProfileStatus.failure when profile == null => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ElsaSpace.space4),
          child: ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: s.profileErrorTitle,
            message: s.profileLoadError,
            actionLabel: s.retry,
            onAction: () =>
                context.read<ProfileBloc>().add(const ProfileRetried()),
          ),
        ),
      ),
      _ when profile == null => Semantics(
        label: s.loading,
        child: ListView(
          padding: _padding,
          children: const [
            ElsaSkeleton(height: 160, borderRadius: ElsaRadius.mdAll),
            SizedBox(height: ElsaSpace.space4),
            ElsaSkeletonListItem(),
            SizedBox(height: ElsaSpace.space4),
            ElsaSkeletonListItem(),
          ],
        ),
      ),
      _ => _ProfileContent(
        state: state,
        profile: profile,
        onReopened: onReopened,
        onOpenClub: onOpenClub,
      ),
    };
  }

  static const _padding = EdgeInsets.symmetric(
    horizontal: ElsaSpace.space4,
    vertical: ElsaSpace.space2,
  );
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.state,
    required this.profile,
    required this.onReopened,
    this.onOpenClub,
  });

  final ProfileState state;
  final Profile profile;
  final VoidCallback onReopened;
  final VoidCallback? onOpenClub;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    final gettingStarted = context.watch<GettingStartedBloc>().state;
    final showEntry =
        gettingStarted.ready &&
        gettingStarted.hidden &&
        !gettingStarted.allDone;
    final review = profile.zones.needsReview(bloc.now());
    final s = context.strings;
    const gap = SizedBox(height: ElsaSpace.space6);

    // Columna en un `SingleChildScrollView`: la pantalla es corta y así se
    // construye entera (lectores de pantalla y pruebas).
    return SingleChildScrollView(
      padding: ProfileTab._padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(state: state, profile: profile),
          if (review) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaPressable(
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.trainingZones,
                arguments: const ZonesArgs(),
              ),
              semanticLabel: s.profileZonesReviewBody,
              builder: (_, _) => ElsaNotice(
                message: s.profileZonesReviewBody,
                kind: ElsaNoticeKind.warning,
              ),
            ),
          ],
          // Propuesto: «Primeros pasos» va arriba (en Penpot está al final)
          // para que lo pendiente del onboarding se vea sin desplazarse.
          if (showEntry) ...[
            const SizedBox(height: ElsaSpace.space4),
            GettingStartedProfileEntry(onReopened: onReopened),
          ],
          gap,
          _Stats(state: state),
          gap,
          _Recent(state: state),
          gap,
          _SectionTitle(
            title: s.profileGoalsTitle,
            actionLabel: s.profileSeeAllGoals,
            onAction: () => showElsaToast(context, message: s.comingSoon),
          ),
          const SizedBox(height: ElsaSpace.space2),
          const ElsaSkeletonListItem(),
          if (onOpenClub != null) ...[
            gap,
            ClubElsaSummaryCard(onOpen: onOpenClub!),
          ],
          gap,
          const _Community(),
          gap,
          _SectionTitle(title: s.profilePlanTitle),
          const SizedBox(height: ElsaSpace.space2),
          const ElsaSkeleton(height: 120, borderRadius: ElsaRadius.mdAll),
          const SizedBox(height: ElsaSpace.space6),
        ],
      ),
    );
  }
}

/// Título de sección con acción de texto a la derecha («Ver todo»).
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.elsaText.titleMd),
        ),
      ),
      if (actionLabel != null)
        ElsaButton(
          label: actionLabel!,
          variant: ElsaButtonVariant.text,
          onPressed: onAction,
        ),
    ],
  );
}

/// Cabecera: avatar, nombre, ubicación, nivel, Strava, racha, «Mis QRs»,
/// «Editar perfil» y contadores.
class _Header extends StatelessWidget {
  const _Header({required this.state, required this.profile});

  final ProfileState state;
  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;
    final t = context.elsaText;
    final summary = state.summary;
    final level = profile.personal.level;
    final strava = state.strava;
    final lastSync = strava?.lastSyncAt;
    final location = s.profileLocation(
      profile.personal.city,
      profile.personal.country,
    );
    final url = profile.photoUrl;
    final clubs = context.watch<MyClubsBloc>().state;
    String count(int? v) => v == null ? '—' : s.profileCount(v);

    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ElsaAvatar(
                name: profile.personal.fullName,
                size: ElsaAvatar.large,
                image: url == null ? null : NetworkImage(url),
              ),
              const SizedBox(width: ElsaSpace.space4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.personal.fullName,
                      style: t.titleSection,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (location.isNotEmpty) ...[
                      const SizedBox(height: ElsaSpace.space1),
                      Text(
                        location,
                        style: t.bodySm.copyWith(color: c.textSecondary),
                      ),
                    ],
                    const SizedBox(height: ElsaSpace.space2),
                    Wrap(
                      spacing: ElsaSpace.space2,
                      runSpacing: ElsaSpace.space2,
                      children: [
                        if (level != null)
                          ElsaBadge(
                            label: levelLabel(s, level),
                            status: ElsaStatus.info,
                          ),
                        if (state.stravaLinked)
                          ElsaBadge(
                            label: lastSync == null
                                ? s.profileStravaConnected
                                : s.profileStravaSynced(
                                    context
                                        .read<ProfileBloc>()
                                        .now()
                                        .difference(lastSync),
                                  ),
                            status: ElsaStatus.success,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (summary != null && summary.streakDays > 0) ...[
            const SizedBox(height: ElsaSpace.space3),
            Text(
              s.profileStreak(summary.streakDays),
              style: t.bodySmMedium.copyWith(color: c.textBrand),
            ),
          ],
          if (!state.stravaLinked) ...[
            const SizedBox(height: ElsaSpace.space4),
            ElsaButton(
              label: s.profileConnectStrava,
              expand: true,
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.integrations),
            ),
          ],
          const SizedBox(height: ElsaSpace.space4),
          Row(
            children: [
              Expanded(
                child: ElsaButton(
                  label: s.profileMyQrs,
                  variant: ElsaButtonVariant.outlineBrand,
                  expand: true,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.tickets),
                ),
              ),
              const SizedBox(width: ElsaSpace.space3),
              Expanded(
                child: ElsaButton(
                  label: s.profileEdit,
                  variant: ElsaButtonVariant.outlineBrand,
                  expand: true,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(AppRoutes.editProfile),
                ),
              ),
            ],
          ),
          if (summary != null) ...[
            const SizedBox(height: ElsaSpace.space4),
            Row(
              children: [
                Expanded(
                  // Propuesto: abre «Descubrir deportistas».
                  child: ElsaPressable(
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.discover),
                    builder: (_, _) => ElsaMetric(
                      label: s.profileFollowing,
                      value: count(state.counts?.following),
                    ),
                  ),
                ),
                Expanded(
                  child: ElsaMetric(
                    label: s.profileFollowers,
                    value: count(state.counts?.followers),
                  ),
                ),
                Expanded(
                  child: ElsaMetric(
                    label: s.profileClubs,
                    value: count(
                      clubs.status == MyClubsStatus.ready
                          ? clubs.mine.length
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: ElsaSpace.space4),
            // Propuesto: Penpot no trae cómo publicar un texto.
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ElsaLinkArrow(
                label: s.composeEntry,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.composePost),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// «Estadísticas históricas»: periodo, deporte y seis métricas.
class _Stats extends StatelessWidget {
  const _Stats({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<ProfileBloc>();
    final summary = state.summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: s.profileStatsTitle),
        const SizedBox(height: ElsaSpace.space3),
        ElsaSegmented(
          options: statsPeriodOptions(s),
          selected: state.period,
          semanticLabel: s.profileStatsTitle,
          onChanged: (StatsPeriod p) => bloc.add(ProfilePeriodChanged(p)),
        ),
        const SizedBox(height: ElsaSpace.space3),
        Wrap(
          spacing: ElsaSpace.space2,
          runSpacing: ElsaSpace.space2,
          children: [
            for (final e in statsSportOptions(s).entries)
              ElsaChip(
                label: e.value,
                dense: true,
                selected: state.sport == e.key,
                onSelected: (_) => bloc.add(ProfileSportChanged(e.key)),
              ),
          ],
        ),
        const SizedBox(height: ElsaSpace.space4),
        switch (state.summaryStatus) {
          ProfileStatus.loading when summary == null => const ElsaSkeleton(
            height: 120,
            borderRadius: ElsaRadius.mdAll,
          ),
          ProfileStatus.failure => ElsaScreenState(
            kind: ElsaScreenStateKind.error,
            title: s.profileErrorTitle,
            message: s.profileSummaryError,
            actionLabel: s.retry,
            onAction: () => bloc.add(ProfilePeriodChanged(state.period)),
          ),
          _ when state.hasNoActivities => ElsaScreenState(
            kind: ElsaScreenStateKind.empty,
            title: s.profileNoActivitiesTitle,
            message: s.profileNoActivitiesMessage,
            actionLabel: state.stravaLinked ? null : s.profileConnectStrava,
            onAction: state.stravaLinked
                ? null
                : () => Navigator.of(context).pushNamed(AppRoutes.integrations),
          ),
          _ => _StatsGrid(
            stats: summary!.stats,
            challenges: state.challengeCount(bloc.now()),
            miles: state.miles,
          ),
        },
      ],
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({
    required this.stats,
    required this.challenges,
    required this.miles,
  });

  final ProfileStats stats;

  /// `null` si no se pudieron cargar.
  final int? challenges;
  final bool miles;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final metrics = [
      ElsaMetric(
        label: s.profileStatDistance,
        value: s.profileDistance(stats.distanceKm, miles: miles),
      ),
      ElsaMetric(
        label: s.profileStatTime,
        value: s.profileDuration(stats.minutes),
      ),
      ElsaMetric(
        label: s.profileStatElevation,
        value: s.profileElevation(stats.elevationM),
      ),
      ElsaMetric(
        label: s.profileStatActivities,
        value: s.profileCount(stats.activities),
      ),
      ElsaMetric(
        label: s.profileStatEvents,
        value: s.profileCount(stats.events),
      ),
      ElsaMetric(
        label: s.profileStatChallenges,
        value: challenges == null ? '—' : s.profileCount(challenges!),
      ),
    ];
    // Tres columnas (dos filas), como en Penpot.
    return ElsaCard(
      child: Column(
        children: [
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: ElsaSpace.space4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final m in metrics.skip(row * 3).take(3))
                  Expanded(child: m),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// «Actividad reciente».
class _Recent extends StatelessWidget {
  const _Recent({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final recent = state.summary?.recent ?? const <RecentActivity>[];
    if (recent.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          title: s.profileRecentTitle,
          actionLabel: s.profileSeeAll,
          onAction: () => showElsaToast(context, message: s.comingSoon),
        ),
        const SizedBox(height: ElsaSpace.space2),
        for (final a in recent) ...[
          if (a != recent.first) const SizedBox(height: ElsaSpace.space2),
          ElsaMediaListItem(
            title: a.name,
            date: s.shortDate(a.date),
            metric: ElsaMetric(
              label: s.profileStatDistance,
              value: s.profileDistance(a.distanceKm, miles: state.miles),
            ),
          ),
        ],
      ],
    );
  }
}

/// «Presencia en comunidad»: mis clubes y mi rol. Tocar uno lo abre
/// (propuesto).
class _Community extends StatelessWidget {
  const _Community();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final clubs = context.watch<MyClubsBloc>().state.mine;
    if (clubs.isEmpty) return const SizedBox.shrink();
    return ElsaListGroup(
      title: s.profileCommunityTitle,
      rows: [
        for (final c in clubs)
          ElsaListRow(
            label: c.name,
            value: clubRoleLabel(s, c.role, short: true),
            onTap: () => openClub(context, c),
          ),
      ],
    );
  }
}
