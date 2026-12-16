import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/challenges/data/repositories/challenges_repository_impl.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_change.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_failure.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_query.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/join_challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/validators/challenge_validators.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_actions/challenge_actions_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_detail/challenge_detail_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_form/challenge_form_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_list/challenge_list_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_progress/challenge_progress_bloc.dart';
import 'package:app_elsa_360/features/challenges/presentation/bloc/challenge_ranking/challenge_ranking_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_detail/club_detail_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/widgets/club_item_body.dart'
    show ClubItemStatus;
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_search/club_search_bloc.dart'
    show ClubMore;
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'challenges_test_helpers.dart';

Matcher fails(ChallengeFailureType type) => isA<Err<dynamic>>().having(
  (e) => (e.failure as ChallengeFailure).type,
  'type',
  type,
);

void main() {
  late ChallengesWorld w;
  setUp(() => w = ChallengesWorld());

  List<String> ids(Iterable<Challenge> all) => [for (final c in all) c.id];

  group('repositorio', () {
    test('entrar se ve al instante y se confirma', () async {
      final before = await w.load(RetosFake.quickId);
      w.changes.clear();
      final sent = w.repository.join(RetosFake.quickId);
      await Future<void>.delayed(Duration.zero);
      final first = (w.changes.first as ChallengeUpdated).challenge;
      expect(first.joined, isTrue);
      expect(first.participants, before.participants + 1);
      await sent;
      await ChallengesWorld.flush();
      expect(w.changes.last, isA<ChallengeRankingChanged>());
      expect(
        (await w.load(RetosFake.quickId)).participants,
        first.participants,
      );
    });

    test('entrar falla: vuelve a como estaba', () async {
      final before = await w.load(RetosFake.joinFailsId);
      w.changes.clear();
      expect(
        await w.repository.join(RetosFake.joinFailsId),
        fails(ChallengeFailureType.saveFailed),
      );
      await ChallengesWorld.flush();
      final all = w.changes.whereType<ChallengeUpdated>().toList();
      expect([for (final c in all) c.challenge.joined], [true, false]);
      expect(all.last.challenge.participants, before.participants);
    });

    test('dos toques seguidos: un solo envío', () async {
      final before = await w.load(RetosFake.quickId);
      await (
        w.repository.join(RetosFake.quickId),
        w.repository.join(RetosFake.quickId),
      ).wait;
      expect(
        (await w.load(RetosFake.quickId)).participants,
        before.participants + 1,
      );
    });

    test('sin conexión, la actividad queda pendiente y suma después', () async {
      await w.load(RetosFake.rankingId);
      w.remote.offline = true;
      expect(
        await w.repository.record(ride(testNow, km: 8)),
        fails(ChallengeFailureType.offline),
      );
      w.remote.offline = false;
      expect((await w.load(RetosFake.rankingId)).progress.value, 70);
      // No se vuelve a enviar.
      expect((await w.load(RetosFake.rankingId)).progress.value, 70);
    });

    test('quitar una actividad baja el avance', () async {
      await w.load(RetosFake.rankingId);
      await w.repository.record(ride(testNow, id: 'x', km: 8));
      await w.repository.forget('x');
      expect((await w.load(RetosFake.rankingId)).progress.value, 62);
    });

    Future<double> value(ChallengesRepositoryImpl r) async =>
        (await r.getChallenge(RetosFake.rankingId)).ok.progress.value;

    test('lo pendiente sobrevive a cerrar la app, en orden', () async {
      w.remote.offline = true;
      await w.repository.record(ride(testNow, id: 'a', km: 8));
      await w.repository.record(
        ride(testNow.add(const Duration(hours: 2)), id: 'b', km: 5),
      );
      await w.repository.forget('a');
      expect(w.clubs.challengesLocal.saved, hasLength(1));

      // Se abre otra vez, aún sin conexión, y se suma algo más.
      final reopened = w.clubs.newChallenges();
      await reopened.record(
        ride(testNow.add(const Duration(hours: 4)), id: 'c', km: 1),
      );
      w.remote.offline = false;
      expect(await value(w.clubs.newChallenges()), 68);
      expect(w.clubs.challengesLocal.saved, isEmpty);
    });

    test('otra cuenta no envía lo pendiente; al volver, sí', () async {
      w.remote.failRecords = true;
      await w.repository.record(ride(testNow, km: 8));
      w.remote.failRecords = false;
      final laura = w.clubs.viewer;
      w.clubs.viewer = const PersonRef(id: 'u-otra', name: 'Otra');
      expect(await value(w.repository), 62);
      w.clubs.viewer = laura;
      expect(await value(w.repository), 70);
    });

    test('sin almacenamiento en el equipo sigue en memoria', () async {
      w.clubs.challengesLocal.broken = true;
      w.remote.offline = true;
      await w.repository.record(ride(testNow, km: 8));
      w.remote.offline = false;
      expect(await value(w.repository), 70);
    });

    test('si no se puede enviar, los retos se ven igual', () async {
      w.remote.failRecords = true;
      await w.repository.record(ride(testNow, km: 8));
      expect(await value(w.repository), 62);
    });

    test('una actividad rechazada se descarta y no frena las demás', () async {
      w.remote.rejectedActivity = 'mala';
      w.remote.offline = true;
      await w.repository.record(ride(testNow, id: 'mala', km: 8));
      await w.repository.record(
        ride(testNow.add(const Duration(hours: 2)), id: 'buena', km: 5),
      );
      w.remote.offline = false;
      expect(await value(w.repository), 67);
      expect(w.clubs.challengesLocal.saved, isEmpty);
    });

    test('la celebración vista sin conexión no se repite al reabrir', () async {
      await w.load(RetosFake.rankingId);
      await w.repository.record(ride(testNow, km: 50));
      w.remote.offline = true;
      await w.repository.markCelebrated(RetosFake.rankingId);
      w.remote.offline = false;
      final c = await w.clubs.newChallenges().getChallenge(RetosFake.rankingId);
      expect(c.ok.isReached, isTrue);
      expect(c.ok.celebrated, isTrue);
    });

    test('lo que se sabe que no se puede no se envía', () async {
      final full = await w.load(RetosFake.fullId);
      final over = await w.load(RetosFake.finishedId);
      final join = JoinChallenge(w.repository, now: () => testNow);
      expect(
        await join(JoinChallengeParams(full)),
        fails(ChallengeFailureType.full),
      );
      expect(
        await join(JoinChallengeParams(over.left())),
        fails(ChallengeFailureType.closed),
      );
    });
  });

  group('ChallengeListBloc', () {
    test('carga, pagina sin repetir y no pide dos veces', () async {
      final bloc = w.list();
      final first = await w.openList(bloc);
      expect(first.visible(testNow), hasLength(10));
      expect(first.sportCounts[GoalSport.cycling], 13);

      final more = until(bloc.stream, (s) => s.cursor == null);
      bloc
        ..add(const ChallengeMoreRequested())
        ..add(const ChallengeMoreRequested());
      final s = await more;
      await ChallengesWorld.flush();
      expect(ids(s.all).toSet(), hasLength(13));
      expect(w.remote.pageRequests, 2);
    });

    test('la página siguiente falla y se reintenta', () async {
      final bloc = w.list();
      await w.openList(bloc);
      w.remote.failMore = true;
      final failed = until(bloc.stream, (s) => s.more == ClubMore.failure);
      bloc.add(const ChallengeMoreRequested());
      expect((await failed).all, hasLength(10));
      w.remote.failMore = false;
      final ok = until(bloc.stream, (s) => s.all.length == 13);
      bloc.add(const ChallengeMoreRequested());
      await ok;
    });

    test('filtros y orden', () async {
      final bloc = w.list();
      await w.openList(bloc);
      Future<List<Challenge>> apply(ChallengeFilter f) async {
        final wait = until(
          bloc.stream,
          (s) => s.filter == f && s.status == ChallengeListStatus.ready,
        );
        bloc.add(ChallengeFilterChanged(f));
        return (await wait).visible(testNow);
      }

      expect(
        await apply(const ChallengeFilter(sports: {GoalSport.running})),
        isEmpty,
      );
      expect(
        ids(
          await apply(
            const ChallengeFilter(
              view: ChallengeView.finished,
              sports: {GoalSport.running},
            ),
          ),
        ),
        ['r-correr'],
      );
      final ending = await apply(
        const ChallengeFilter(sort: ChallengeSort.endingSoon),
      );
      expect(ending.first.id, RetosFake.quickId);
      final mine = await apply(const ChallengeFilter(view: ChallengeView.mine));
      expect(mine.every((c) => c.joined), isTrue);
    });

    test('error, y refrescar con error deja lo que había', () async {
      w.remote.failLoads = true;
      final bloc = w.list();
      expect((await w.openList(bloc)).status, ChallengeListStatus.failure);
      w.remote.failLoads = false;
      await w.openList(bloc);
      w.remote.failLoads = true;
      final wait = until(bloc.stream, (s) => s.refreshFailedId == 1);
      bloc.add(const ChallengeListRefreshed());
      expect((await wait).all, hasLength(10));
    });

    test('sin retos', () async {
      w = ChallengesWorld(emptyWorld: true);
      expect((await w.openList(w.list())).all, isEmpty);
    });
  });

  group('entrar y salir', () {
    test('descubrir, mis retos, detalle y club coinciden', () async {
      final available = w.list();
      final mine = w.list();
      final detail = w.detail();
      final club = w.clubs.detail();
      final home = w.clubs.mine();
      for (final (bloc, view) in [
        (available, ChallengeView.available),
        (mine, ChallengeView.mine),
      ]) {
        final ready = until(
          bloc.stream,
          (s) => s.filter.view == view && s.status == ChallengeListStatus.ready,
        );
        bloc.add(ChallengeFilterChanged(ChallengeFilter(view: view)));
        await ready;
      }
      await w.openDetail(detail, RetosFake.clubOpenId);
      await w.clubs.openDetail(
        club,
        RetosFake.elsaClubId,
        section: ClubSection.challenges,
      );
      await w.clubs.openMine(home);

      List<bool> seen() => [
        ids(available.state.visible(testNow)).contains(RetosFake.clubOpenId),
        ids(mine.state.visible(testNow)).contains(RetosFake.clubOpenId),
        detail.state.challenge!.joined,
        club.state.challenges
            .firstWhere((c) => c.id == RetosFake.clubOpenId)
            .joined,
        ids(home.state.challenges).contains(RetosFake.clubOpenId),
      ];
      expect(seen(), [true, false, false, false, false]);

      final actions = w.actions();
      expect(
        await w.act(
          actions,
          ChallengeJoinRequested(
            detail.state.challenge!,
            club: detail.state.club,
          ),
        ),
        ChallengeNotice.joined,
      );
      expect(seen(), [false, true, true, true, true]);

      expect(
        await w.act(actions, ChallengeLeft(detail.state.challenge!)),
        ChallengeNotice.left,
      );
      expect(seen(), [true, false, false, false, false]);
    });

    test('se llena justo antes: se revierte y avisa', () async {
      final c = await w.load(RetosFake.lastSpotId);
      expect(
        await w.act(w.actions(), ChallengeJoinRequested(c)),
        ChallengeNotice.full,
      );
      expect((w.changes.last as ChallengeUpdated).challenge.joined, isFalse);
    });

    test('falla, lleno, cerrado y club ajeno: cada uno su aviso', () async {
      final actions = w.actions();
      Future<ChallengeNotice?> join(String id) async =>
          w.act(actions, ChallengeJoinRequested((await w.load(id)).left()));
      expect(await join(RetosFake.joinFailsId), ChallengeNotice.actionFailed);
      expect(await join(RetosFake.fullId), ChallengeNotice.full);
      expect(await join(RetosFake.closedId), ChallengeNotice.over);
      expect(await join(RetosFake.clubOpenId), ChallengeNotice.forbidden);
    });

    test('salir falla: sigo dentro con mi avance', () async {
      final c = await w.load(RetosFake.rankingId);
      w.remote.failSaves = true;
      expect(
        await w.act(w.actions(), ChallengeLeft(c)),
        ChallengeNotice.actionFailed,
      );
      expect((w.changes.last as ChallengeUpdated).challenge.progress.value, 62);
    });

    test('salir y volver: se pierde lo acumulado', () async {
      final actions = w.actions();
      await w.act(actions, ChallengeLeft(await w.load(RetosFake.rankingId)));
      await w.act(
        actions,
        ChallengeJoinRequested(await w.load(RetosFake.rankingId)),
      );
      expect((await w.load(RetosFake.rankingId)).progress.value, 0);
    });
  });

  group('ChallengeDetailBloc', () {
    test('el reto de un club trae el club; uno borrado no está', () async {
      final bloc = w.detail();
      expect(
        (await w.openDetail(bloc, RetosFake.clubId)).club?.id,
        RetosFake.elsaClubId,
      );
      await ChallengesWorld.flush();
      expect((await w.openDetail(bloc, 'nada')).status, ClubItemStatus.gone);
      w.remote.failLoads = true;
      expect(
        (await w.openDetail(bloc, RetosFake.clubId)).status,
        ClubItemStatus.failure,
      );
    });

    test('clubes: inscribir el que administro', () async {
      final bloc = w.detail();
      final ready = until(
        bloc.stream,
        (s) => s.clubsStatus == ChallengeClubsStatus.ready,
      );
      await w.openDetail(bloc, RetosFake.rankingId, tab: ChallengeTab.clubs);
      final s = await ready;
      expect(s.clubs.rows, hasLength(2));
      final club = s.clubs.enrollable.first;

      final added = until(bloc.stream, (s) => s.clubs.rows.length == 3);
      expect(
        await w.act(w.actions(), ChallengeClubEnrolled(s.challenge!, club)),
        ChallengeNotice.enrolled,
      );
      expect((await added).clubs.enrollable, isNot(contains(club)));
    });

    test('sincronizar sin nada conectado lleva a Integraciones', () async {
      w = ChallengesWorld(connected: false);
      final bloc = w.detail();
      await w.openDetail(bloc, RetosFake.rankingId);
      final wait = until(bloc.stream, (s) => s.syncId == 1);
      bloc.add(const ChallengeSyncRequested());
      expect((await wait).syncResult, ChallengeSyncResult.notConnected);
    });
  });

  group('ChallengeRankingBloc', () {
    test('Freemium: los 10 primeros y mi puesto; Pro, por páginas', () async {
      final bloc = w.ranking();
      final s = await w.openRanking(bloc, RetosFake.rankingId);
      expect(s.limited, isTrue);
      expect(s.rows, hasLength(10));
      expect(s.cursor, isNull);
      expect(s.mineBelow!.position, greaterThan(10));

      var wait = until(bloc.stream, (s) => !s.limited);
      w.clubs.billing.setPro(true);
      bloc.add(const ChallengeRankingUnlocked());
      expect((await wait).rows, hasLength(20));
      wait = until(bloc.stream, (s) => s.rows.length == 40);
      bloc.add(const ChallengeRankingMoreRequested());
      final full = await wait;
      expect(full.mineBelow, isNull);
      expect([
        for (final r in full.rows) r.position,
      ], List.generate(40, (i) => i + 1));

      w.remote.failMore = true;
      final failed = until(bloc.stream, (s) => s.more == ClubMore.failure);
      bloc.add(const ChallengeRankingMoreRequested());
      expect((await failed).rows, hasLength(40));
    });

    test('sin nadie: vacío; y error con reintento', () async {
      final bloc = w.ranking();
      expect((await w.openRanking(bloc, RetosFake.emptyId)).rows, isEmpty);
      w.remote.failLoads = true;
      expect(
        (await w.openRanking(bloc, RetosFake.emptyId)).status,
        ChallengeRankingStatus.failure,
      );
    });
  });

  group('actividades', () {
    test('una salida sincronizada mueve el avance y el ranking', () async {
      w.progress();
      final detail = w.detail();
      await w.openDetail(detail, RetosFake.rankingId);
      final ranking = w.ranking();
      final before = (await w.openRanking(ranking, RetosFake.rankingId)).mine!;

      final moved = until(
        ranking.stream,
        (s) => s.mine != null && s.mine!.score != before.score,
      );
      final synced = until(detail.stream, (s) => s.syncId == 1);
      detail.add(const ChallengeSyncRequested());
      expect((await synced).syncAdded, greaterThan(0));
      final mine = (await moved).mine!;
      expect(mine.score, closeTo(62 + 27.4, .01));
      expect(mine.position, lessThan(before.position));
      expect(detail.state.challenge!.progress.value, mine.score);
    });

    test('cumplir la meta se celebra una sola vez', () async {
      final progress = w.progress();
      final c = await w.load(RetosFake.quickId);
      await w.act(w.actions(), ChallengeJoinRequested(c));
      final wait = until(progress.stream, (s) => s.celebrating != null);
      await w.sync(IntegrationProvider.garmin);
      expect((await wait).celebrating!.id, RetosFake.quickId);

      final closed = until(progress.stream, (s) => s.celebrating == null);
      progress.add(const ChallengeCelebrationClosed());
      await closed;

      // Más actividades o volver a cargar no la repiten.
      await w.repository.record(ride(testNow, id: 'otra', km: 2));
      await w.repository.getActive();
      expect((await w.load(RetosFake.quickId)).celebrated, isTrue);
      expect(progress.state.celebrating, isNull);

      // Ni abrir la app de nuevo.
      final again = w.progress();
      await w.repository.getActive();
      await ChallengesWorld.flush();
      expect(again.state.celebrating, isNull);
    });

    test('marcar la sesión de hoy suma; sincronizarla no la duplica', () async {
      w.progress();
      final session = await w.today();
      await w.load(RetosFake.rankingId);
      await w.markDone(session.id);
      await ChallengesWorld.flush();
      final km = session.distanceKm!;
      expect(
        (await w.load(RetosFake.rankingId)).progress.value,
        closeTo(62 + km, .01),
      );
      await w.sync(IntegrationProvider.garmin);
      await ChallengesWorld.flush();
      expect(
        (await w.load(RetosFake.rankingId)).progress.value,
        closeTo(62 + 27.4, .01),
      );
    });

    test('si no se puede enviar no avisa y se reintenta al cargar', () async {
      w.progress();
      await w.load(RetosFake.rankingId);
      w.remote.failRecords = true;
      await w.sync(IntegrationProvider.garmin);
      await ChallengesWorld.flush();
      w.remote.failRecords = false;
      expect(
        (await w.load(RetosFake.rankingId)).progress.value,
        closeTo(89.4, .01),
      );
    });
  });

  group('ChallengeFormBloc', () {
    const fields = ChallengeFields(
      description: 'Sumemos',
      range: '01/01/2027 a 31/01/2027',
      metric: ChallengeMetric.elevation,
      goal: '5.000 m',
    );

    test('errores tras el primer intento y crea en el club', () async {
      final club = w.clubs.detail();
      await w.clubs.openDetail(
        club,
        ClubsFake.caleraId,
        section: ClubSection.challenges,
      );
      final bloc = w.form();
      final errors = until(bloc.stream, (s) => s.showErrors);
      bloc
        ..add(const ChallengeFormStarted(ClubsFake.caleraId))
        ..add(const ChallengeFormSubmitted());
      expect((await errors).errors, {
        ChallengeField.description: ChallengeFieldError.empty,
        ChallengeField.range: ChallengeFieldError.empty,
        ChallengeField.goal: ChallengeFieldError.empty,
      });

      final dirty = until(bloc.stream, (s) => s.fields == fields);
      bloc.add(const ChallengeFieldsChanged(fields));
      expect((await dirty).errors, isEmpty);
      expect(bloc.state.dirty, isTrue);

      final saved = until(
        bloc.stream,
        (s) => s.status == ChallengeFormStatus.saved,
      );
      bloc.add(const ChallengeFormSubmitted());
      expect((await saved).dirty, isFalse);
      await ChallengesWorld.flush();
      expect(club.state.challenges.single.goal.amount, 5000);
    });

    test('quien no administra el club no puede; el error conserva lo '
        'escrito', () async {
      final bloc = w.form();
      final failed = until(bloc.stream, (s) => s.failure != null);
      bloc
        ..add(const ChallengeFormStarted(RetosFake.elsaClubId))
        ..add(const ChallengeFieldsChanged(fields))
        ..add(const ChallengeFormSubmitted());
      final s = await failed;
      expect(s.failure!.type, ChallengeFailureType.forbidden);
      expect(s.fields, fields);
    });

    test(
      'editar uno empezado: la meta queda fija y cerrar lo termina',
      () async {
        final calera = await w.clubs.club(ClubsFake.caleraId);
        final started = (await w.repository.create(
          calera,
          ChallengeDraft(
            description: 'Hola',
            start: DateTime(2026, 12),
            end: DateTime(2026, 12, 20),
            metric: ChallengeMetric.distance,
            amount: 100,
          ),
        )).ok;
        final bloc = w.form();
        final saved = until(
          bloc.stream,
          (s) => s.status == ChallengeFormStatus.saved,
        );
        bloc
          ..add(ChallengeFormStarted(calera.id, editing: started))
          ..add(
            ChallengeFieldsChanged(
              ChallengeFields.of(started)
                  .copyWith(range: '01/12/2026 a 25/12/2026'),
            ),
          )
          ..add(const ChallengeFormSubmitted());
        expect((await saved).locked, isTrue);
        final edited = await w.load(started.id);
        expect(edited.end, DateTime(2026, 12, 25));

        expect(
          await w.act(w.actions(), ChallengeCloseRequested(edited, calera)),
          ChallengeNotice.closed,
        );
        expect((await w.load(started.id)).closedAt, testNow);
      },
    );
  });
}
