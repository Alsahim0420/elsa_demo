import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_query.dart';
import 'package:app_elsa_360/features/challenges/domain/entities/challenge_ranking.dart';
import 'package:app_elsa_360/features/challenges/domain/services/challenge_pace.dart';
import 'package:app_elsa_360/features/challenges/domain/services/challenge_period.dart';
import 'package:app_elsa_360/features/challenges/domain/services/challenge_permissions.dart';
import 'package:app_elsa_360/features/challenges/domain/services/challenge_ranker.dart';
import 'package:app_elsa_360/features/challenges/domain/services/challenge_scoring.dart';
import 'package:app_elsa_360/features/challenges/domain/validators/challenge_validators.dart';
import 'package:app_elsa_360/features/challenges/presentation/widgets/challenge_texts.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club.dart';
import 'package:app_elsa_360/features/goals/domain/entities/goal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'challenges_test_helpers.dart';

const s = AppStringsEs();

void main() {
  final joined = DateTime(2026, 12, 5, 18);
  const outings = ChallengeGoal.outings(3, minKm: 80);

  group('qué actividades cuentan', () {
    bool counts(DateTime at, {Challenge? c, DateTime? from}) =>
        ChallengeScoring.counts(c ?? challenge(), from ?? joined, ride(at));

    test('desde el día en que me uní, aunque fuera antes de esa hora', () {
      expect(counts(DateTime(2026, 12, 4, 23, 59)), isFalse);
      expect(counts(DateTime(2026, 12, 5)), isTrue);
      expect(counts(DateTime(2026, 12, 5, 6)), isTrue);
    });

    test('el primer y el último día, completos', () {
      final early = DateTime(2026, 11, 20);
      expect(counts(DateTime(2026, 11, 30, 23, 59), from: early), isFalse);
      expect(counts(DateTime(2026, 12), from: early), isTrue);
      expect(counts(DateTime(2026, 12, 31, 23, 59)), isTrue);
      expect(counts(DateTime(2027)), isFalse);
    });

    test('cerrado antes: lo posterior al cierre no cuenta', () {
      final c = challenge(closedAt: DateTime(2026, 12, 8, 12));
      expect(counts(DateTime(2026, 12, 8, 11), c: c), isTrue);
      expect(counts(DateTime(2026, 12, 8, 13), c: c), isFalse);
    });

    test('solo el deporte del reto, y bajo techo si el reto lo admite', () {
      final at = DateTime(2026, 12, 9, 6);
      bool c(Challenge x, {GoalSport? sport, bool indoor = false}) =>
          ChallengeScoring.counts(
            x,
            joined,
            ride(at, sport: sport ?? GoalSport.cycling, indoor: indoor),
          );
      expect(c(challenge(), sport: GoalSport.running), isFalse);
      expect(
        c(challenge(sport: GoalSport.running), sport: GoalSport.running),
        isTrue,
      );
      expect(c(challenge(), indoor: true), isTrue);
      expect(c(challenge(indoor: false), indoor: true), isFalse);
    });

    test('las salidas piden su distancia mínima (incluida)', () {
      bool c(double km) => ChallengeScoring.counts(
        challenge(goal: outings),
        joined,
        ride(DateTime(2026, 12, 9), km: km),
      );
      expect(c(79.9), isFalse);
      expect(c(80), isTrue);
    });

    test('sin el dato que se mide no suma', () {
      final c = challenge(
        goal: const ChallengeGoal(ChallengeMetric.elevation, 500),
      );
      expect(counts(DateTime(2026, 12, 9), c: c), isFalse);
    });
  });

  group('avance', () {
    ChallengeProgress of(Challenge c, List<dynamic> all) =>
        ChallengeScoring.progress(c, joined, all.cast());

    test('cada meta suma en su unidad', () {
      final all = [
        ride(DateTime(2026, 12, 6), km: 40, elevation: 700, minutes: 90),
        ride(DateTime(2026, 12, 7), km: 20.5, elevation: 100, minutes: 45),
      ];
      double value(ChallengeMetric m) =>
          of(challenge(goal: ChallengeGoal(m, 9999)), all).value;
      expect(value(ChallengeMetric.distance), 60.5);
      expect(value(ChallengeMetric.elevation), 800);
      expect(value(ChallengeMetric.time), 2.25);
    });

    test('salidas: cuenta las que llegan al mínimo y puntúa sus km', () {
      final p = of(challenge(goal: outings), [
        ride(DateTime(2026, 12, 6), km: 92),
        ride(DateTime(2026, 12, 7), km: 60),
        ride(DateTime(2026, 12, 8), km: 80),
      ]);
      expect(p.value, 2);
      expect(p.score, 172);
      expect(p.reachedAt, isNull);
    });

    test('cumple con la actividad que llega a la meta y sigue sumando', () {
      final p = of(challenge(), [
        // Llegan desordenadas.
        ride(DateTime(2026, 12, 9, 6), km: 50),
        ride(DateTime(2026, 12, 6, 6), km: 60),
        ride(DateTime(2026, 12, 7, 6), km: 40, minutes: 80),
      ]);
      expect(p.value, 150);
      expect(p.reachedAt, DateTime(2026, 12, 7, 7, 20));
    });

    test('parte de lo que ya llevaba', () {
      final p = ChallengeScoring.progress(challenge(), joined, [
        ride(DateTime(2026, 12, 9), km: 10),
      ], from: const ChallengeProgress(value: 62, score: 62));
      expect(p.value, 72);
    });

    test('la misma actividad dos veces suma una', () {
      final a = ride(DateTime(2026, 12, 9), id: 'x', km: 30);
      final b = ride(DateTime(2026, 12, 9), id: 'x', km: 35);
      expect(of(challenge(), [a, b]).value, 35);
    });

    test('la misma salida desde dos dispositivos suma una', () {
      final garmin = ride(DateTime(2026, 12, 9, 6), id: 'g', km: 30);
      final strava = ride(DateTime(2026, 12, 9, 6, 2), id: 's', km: 29.6);
      final later = ride(DateTime(2026, 12, 9, 7), id: 'l', km: 10);
      expect(of(challenge(), [strava, garmin]).value, 30);
      expect(of(challenge(), [strava, garmin, later]).value, 40);
    });

    test('una sesión a mano no se suma si el dispositivo ya la trajo', () {
      final synced = ride(DateTime(2026, 12, 9, 6), km: 30);
      final byHand = ride(DateTime(2026, 12, 9), km: 28, manual: true);
      final second = ride(
        DateTime(2026, 12, 9),
        id: 'm2',
        km: 12,
        manual: true,
      );
      final other = ride(DateTime(2026, 12, 8), km: 20, manual: true);
      expect(of(challenge(), [byHand, synced]).value, 30);
      // Una actividad cubre una sola sesión del día.
      expect(of(challenge(), [byHand, second, synced]).value, 42);
      expect(of(challenge(), [other, synced]).value, 50);
    });
  });

  group('ranking', () {
    RankingScore score(double v, {DateTime? goal, DateTime? last}) =>
        RankingScore(score: v, reachedAt: goal, lastAt: last);
    List<(int, double)> rank(List<RankingScore> all) => [
      for (final r in ChallengeRanker.rank(all)) (r.position, r.score),
    ];
    DateTime d(int day) => DateTime(2026, 12, day);

    test('más acumulado, primero', () {
      expect(rank([score(50), score(120), score(80)]), [
        (1, 120.0),
        (2, 80.0),
        (3, 50.0),
      ]);
    });

    test('empate: primero quien llegó antes a la meta', () {
      final rows = ChallengeRanker.rank([
        score(100, last: d(2)),
        score(100, goal: d(9), last: d(9)),
        score(100, goal: d(4), last: d(10)),
      ]);
      expect([for (final r in rows) r.position], [1, 2, 3]);
      expect(
        ChallengeRanker.compare(
          score(100, goal: d(4), last: d(10)),
          score(100, goal: d(9), last: d(9)),
        ),
        isNegative,
      );
    });

    test('sin meta: quien alcanzó antes ese valor', () {
      expect(
        ChallengeRanker.compare(score(40, last: d(3)), score(40, last: d(5))),
        isNegative,
      );
    });

    test('empate total: comparten puesto y el siguiente salta', () {
      expect(
        [
          for (final r in ChallengeRanker.rank([
            score(90),
            score(60, last: d(3)),
            score(60, last: d(3)),
            score(10),
          ]))
            r.position,
        ],
        [1, 2, 2, 4],
      );
    });
  });

  group('estado según la hora', () {
    test('próximo, en curso, finalizado y cerrado', () {
      final c = challenge();
      expect(c.phase(DateTime(2026, 11, 30, 23, 59)), ChallengePhase.upcoming);
      expect(c.phase(DateTime(2026, 12)), ChallengePhase.running);
      expect(c.phase(DateTime(2026, 12, 31, 23, 59)), ChallengePhase.running);
      expect(c.phase(DateTime(2027)), ChallengePhase.finished);
      expect(
        challenge(closedAt: testNow).phase(testNow),
        ChallengePhase.closed,
      );
    });

    test('días que quedan, que faltan y tiempo transcurrido', () {
      final c = challenge();
      expect(c.daysLeft(testNow), 21);
      expect(c.daysLeft(DateTime(2026, 12, 31, 20)), 0);
      expect(c.daysLeft(DateTime(2027, 2)), 0);
      expect(c.daysToStart(DateTime(2026, 11, 26, 22)), 5);
      expect(c.elapsed(DateTime(2026, 11)), 0);
      expect(c.elapsed(DateTime(2026, 12, 16, 12)), closeTo(.5, .01));
      expect(c.elapsed(DateTime(2027)), 1);
    });

    test('chips de la lista', () {
      final mine = challenge(joinedAt: joined);
      final past = DateTime(2027);
      expect(challenge().matches(null, testNow), isTrue);
      expect(challenge().matches(null, past), isFalse);
      expect(mine.matches(ChallengeView.mine, past), isTrue);
      expect(mine.matches(ChallengeView.available, testNow), isFalse);
      expect(challenge().matches(ChallengeView.finished, past), isTrue);
    });
  });

  group('ritmo', () {
    test('salidas: 1 cada tantos días', () {
      final p = ChallengePace.of(challenge(goal: outings), testNow)!;
      expect(p.everyDays, 7);
      expect(p.demanding, isFalse);
    });

    test('muy exigente: lo que haría falta por día', () {
      final p = ChallengePace.of(
        challenge(goal: const ChallengeGoal(ChallengeMetric.distance, 16000)),
        testNow,
      )!;
      expect(p.perDay, 762);
      expect(p.demanding, isTrue);
    });

    test('cumplido o terminado: nada que calcular', () {
      final done = challenge(
        joinedAt: joined,
        progress: const ChallengeProgress(value: 100, score: 100),
      );
      expect(ChallengePace.of(done, testNow), isNull);
      expect(ChallengePace.of(challenge(), DateTime(2027)), isNull);
    });

    test('el último día todavía cuenta', () {
      final p = ChallengePace.of(challenge(), DateTime(2026, 12, 31, 9))!;
      expect(p.perDay, 100);
    });
  });

  group('permisos', () {
    Club club({ClubStanding standing = ClubStanding.member, ClubRole? role}) =>
        Club(
          id: 'c-elsa',
          name: 'Elsa Club',
          sport: ClubSport.cycling,
          visibility: ClubVisibility.public,
          standing: standing,
          role: role ?? ClubRole.member,
          memberCount: 10,
          adminCount: 2,
        );
    final ofClub = Challenge(
      id: 'h',
      goal: const ChallengeGoal(ChallengeMetric.distance, 100),
      start: DateTime(2026, 12),
      end: DateTime(2026, 12, 31),
      club: const ClubRef(id: 'c-elsa', name: 'Elsa Club'),
    );

    test('participar: abierto, lleno, terminado y ya dentro', () {
      JoinBlock? block(Challenge c, [DateTime? at]) =>
          ChallengePermissions.joinBlock(c, at ?? testNow);
      expect(block(challenge()), isNull);
      // Antes de que empiece también se puede.
      expect(block(challenge(), DateTime(2026, 11, 20)), isNull);
      expect(block(challenge(capacity: 5)), JoinBlock.full);
      expect(block(challenge(), DateTime(2027)), JoinBlock.over);
      expect(block(challenge(joinedAt: joined)), JoinBlock.alreadyIn);
    });

    test('los de un club: solo sus miembros', () {
      JoinBlock? block(Club? c) =>
          ChallengePermissions.joinBlock(ofClub, testNow, club: c);
      expect(block(null), JoinBlock.membersOnly);
      expect(block(club(standing: ClubStanding.none)), JoinBlock.membersOnly);
      expect(block(club()), isNull);
    });

    test('crear, editar y cerrar: administradores, hasta que termine', () {
      final admin = club(role: ClubRole.admin);
      bool manage(Challenge c, Club? x, [DateTime? at]) =>
          ChallengePermissions.canManage(c, at ?? testNow, club: x);
      expect(ChallengePermissions.canCreate(admin), isTrue);
      expect(ChallengePermissions.canCreate(club()), isFalse);
      expect(manage(ofClub, admin), isTrue);
      expect(manage(ofClub, club()), isFalse);
      expect(manage(ofClub, admin, DateTime(2027)), isFalse);
      // Los de ELSA no se editan en la app.
      expect(manage(challenge(), admin), isFalse);
    });

    test('la meta, solo antes de empezar; salir, solo antes del final', () {
      expect(
        ChallengePermissions.canEditGoal(challenge(), DateTime(2026, 11, 30)),
        isTrue,
      );
      expect(ChallengePermissions.canEditGoal(challenge(), testNow), isFalse);
      final mine = challenge(joinedAt: joined);
      expect(ChallengePermissions.canLeave(mine, testNow), isTrue);
      expect(ChallengePermissions.canLeave(mine, DateTime(2027)), isFalse);
      expect(ChallengePermissions.canLeave(challenge(), testNow), isFalse);
    });

    test('inscribir un club: en los de ELSA y si lo administro', () {
      final admin = club(role: ClubRole.admin);
      expect(
        ChallengePermissions.canEnroll(challenge(), admin, testNow),
        isTrue,
      );
      expect(
        ChallengePermissions.canEnroll(challenge(), club(), testNow),
        isFalse,
      );
      expect(ChallengePermissions.canEnroll(ofClub, admin, testNow), isFalse);
    });
  });

  group('formulario', () {
    test('fechas y meta', () {
      ChallengeFieldError? range(String v) =>
          ChallengeValidators.range(v, testNow);
      expect(range(''), ChallengeFieldError.empty);
      expect(range('01/01/2027 a'), ChallengeFieldError.invalidDate);
      expect(
        range('31/01/2027 a 01/01/2027'),
        ChallengeFieldError.endBeforeStart,
      );
      expect(range('01/11/2026 a 09/12/2026'), ChallengeFieldError.pastDate);
      expect(range('01/01/2027 a 31/01/2027'), isNull);
      expect(ChallengeValidators.goal('0'), ChallengeFieldError.invalidNumber);
      expect(ChallengeValidators.goal('5.000 km'), isNull);
      expect(ChallengeValidators.description(''), ChallengeFieldError.empty);
      expect(
        ChallengeValidators.description('x' * 2000),
        ChallengeFieldError.tooLong,
      );
    });

    test('ya empezado: el inicio no se mueve y el final solo se alarga', () {
      ChallengeFieldError? range(String v, {DateTime? now}) =>
          ChallengeValidators.range(v, now ?? testNow, editing: challenge());
      expect(range('02/12/2026 a 31/12/2026'), ChallengeFieldError.startLocked);
      expect(
        range('01/12/2026 a 30/12/2026'),
        ChallengeFieldError.endShortened,
      );
      expect(range('01/12/2026 a 15/01/2027'), isNull);
      expect(
        range('02/12/2026 a 30/12/2026', now: DateTime(2026, 11, 20)),
        isNull,
      );
    });
  });

  group('entidad y textos', () {
    test('entrar y salir ajustan mi participación y el conteo', () {
      final a = challenge().joinedOn(testNow);
      expect((a.joined, a.participants), (true, 6));
      expect(a.joinedOn(testNow).participants, 6);
      final b = a.left();
      expect((b.joined, b.participants), (false, 5));
      expect(b.left().participants, 5);
    });

    test('nombre y avance', () {
      expect(
        challengeName(s, challenge(goal: outings)),
        '3 salidas de 80 km o más',
      );
      expect(challengeName(s, challenge()), 'Rodar 100 km');
      final mine = challenge(
        joinedAt: joined,
        progress: const ChallengeProgress(value: 62, score: 62),
      );
      expect(challengeProgressLabel(s, mine), '62 de 100 km');
      expect(
        rankingName(s, const RankingRow(position: 4, score: 1)),
        s.challengeAnonymous,
      );
    });
  });
}
