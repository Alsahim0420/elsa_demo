import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/coach/data/datasources/fake_coach_remote_data_source.dart';
import 'package:app_elsa_360/features/coach/data/models/coach_models.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_agent.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_card.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_failure.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_message.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_reply.dart';
import 'package:app_elsa_360/features/coach/domain/entities/plan_adjustment.dart';
import 'package:app_elsa_360/features/coach/domain/repositories/coach_repository.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/accept_plan_proposal.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/choose_coach_style.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/clear_coach_history.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/get_coach_team.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/open_conversation.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/read_coach_context.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/reject_plan_proposal.dart';
import 'package:app_elsa_360/features/coach/domain/usecases/send_coach_message.dart';
import 'package:app_elsa_360/features/coach/domain/validators/coach_validators.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/repositories/goals_repository.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/repositories/billing_repository.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';

/// Validadores, simulador, repositorio y casos de uso del coach con las
/// dependencias reales sin latencia.
void main() {
  late FakeCoachRemoteDataSource coachRemote;
  late FakeGoalsRemoteDataSource goalsRemote;

  Future<void> world({
    bool pro = true,
    bool failSaves = false,
    int usedToday = 0,
  }) async {
    coachRemote = FakeCoachRemoteDataSource(
      latency: Duration.zero,
      openLatency: Duration.zero,
      usedToday: usedToday,
    );
    goalsRemote = FakeGoalsRemoteDataSource(
      latency: Duration.zero,
      activeGoalId: 'g-medellin',
      failSaves: failSaves,
    );
    await initTestDependencies(
      coachRemote: coachRemote,
      goalsRemote: goalsRemote,
      billingRemote: FakeBillingRemoteDataSource(
        latency: Duration.zero,
        scenario: pro ? BillingScenario.proAnnual : BillingScenario.freemium,
      ),
    );
    // Sin Inicio nadie entra ni carga el plan: se hace aquí (el plan es
    // de cada persona).
    await sl<ProfileRepository>().load('u-google', name: 'Laura Gómez');
    await sl<BillingRepository>().refresh();
  }

  Future<List<CoachReplyEvent>> send(String text, {String id = 'u-1'}) =>
      sl<SendCoachMessage>()(
        CoachSendRequest(
          agentId: CoachAgent.coachId,
          messageId: id,
          text: text,
        ),
      ).toList();

  String textOf(List<CoachReplyEvent> events) => [
    for (final e in events)
      if (e is CoachReplyDelta) e.text,
  ].join();

  CoachFailure? failureOf(List<CoachReplyEvent> events) =>
      events.whereType<CoachReplyFailed>().firstOrNull?.failure;

  group('CoachValidators', () {
    test('vacío o solo espacios no se envía', () {
      expect(CoachValidators.message(''), CoachMessageError.empty);
      expect(CoachValidators.message('   \n'), CoachMessageError.empty);
    });

    test('máximo 1000 caracteres (sin contar espacios de los bordes)', () {
      expect(CoachValidators.message('a' * 1000), isNull);
      expect(CoachValidators.message('  ${'a' * 1000}  '), isNull);
      expect(CoachValidators.message('a' * 1001), CoachMessageError.tooLong);
    });
  });

  group('respuesta por partes', () {
    setUp(() => world());

    test('normal: empieza, llegan trozos y termina con el cupo', () async {
      final events = await send('¿Cómo voy esta semana?');
      expect(events.first, isA<CoachReplyStarted>());
      expect(events.whereType<CoachReplyDelta>().length, greaterThan(2));
      expect(textOf(events), contains('rodaje suave de 60 min'));
      final done = events.last as CoachReplyDone;
      expect(done.quota.used, 1);
      expect(done.quota.limit, 15);
    });

    test('«hola» trae sugerencias rápidas', () async {
      final events = await send('Hola');
      final s = events.whereType<CoachReplySuggestions>().single;
      expect(s.items, contains('¿Puedo suavizar la sesión de hoy?'));
    });

    test('«suavizar» trae la propuesta de la sesión de hoy al 75 %', () async {
      final events = await send('Dormí mal, ¿puedo suavizar la sesión?');
      final card = events.whereType<CoachReplyCard>().single.card;
      final p = (card as CoachProposalCard).proposal;
      expect(p.kind, PlanAdjustmentKind.soften);
      expect(p.sessionId, 'sesion-hoy');
      expect(p.plannedTss, 210);
      expect(p.proposedTss, 158);
      expect(p.proposedMinutes, 45);
      expect(p.status, ProposalStatus.pending);
    });

    test('resumen y métricas traen su tarjeta', () async {
      final summary = await send('Dame el resumen');
      expect(
        summary.whereType<CoachReplyCard>().single.card,
        isA<CoachSessionSummaryCard>(),
      );
      final metrics = await send('¿Cómo está mi FTP?', id: 'u-2');
      final card = metrics.whereType<CoachReplyCard>().single.card;
      expect((card as CoachMetricsCard).metrics.first.value, '250 W');
    });

    test('error a mitad: llega parte del texto y luego interrupted', () async {
      final events = await send('provoca un error');
      expect(events.first, isA<CoachReplyStarted>());
      expect(events.whereType<CoachReplyDelta>(), isNotEmpty);
      final f = failureOf(events)!;
      expect(f.type, CoachFailureType.interrupted);
      expect(f.canRetry, isTrue);
      expect(events.whereType<CoachReplyDone>(), isEmpty);
    });

    test('sin conexión y rechazado: fallan sin empezar', () async {
      final offline = await send('modo offline');
      expect(offline.single, isA<CoachReplyFailed>());
      expect(failureOf(offline)!.type, CoachFailureType.offline);

      final rejected = await send('algo prohibido', id: 'u-2');
      expect(failureOf(rejected)!.type, CoachFailureType.rejected);
      expect(failureOf(rejected)!.canRetry, isFalse);
    });

    test('un mensaje vacío no sale de la app', () async {
      final events = await send('   ');
      expect(failureOf(events)!.type, CoachFailureType.invalidMessage);
    });

    test('reenviar con el mismo id no duplica el mensaje', () async {
      await send('error', id: 'u-9');
      await send('error', id: 'u-9');
      final r = await sl<OpenConversation>()(CoachAgent.coachId);
      final mine = (r as Ok).value.messages.where(
        (CoachMessage m) => m.id == 'u-9',
      );
      expect(mine.length, 1);
    });
  });

  group('cupo', () {
    test('Free: 1 mensaje al día; el segundo da quota_exceeded', () async {
      await world(pro: false);
      final first = await send('hola');
      expect((first.last as CoachReplyDone).quota.exhausted, isTrue);

      final second = await send('otra', id: 'u-2');
      final f = failureOf(second)!;
      expect(f.type, CoachFailureType.quotaExceeded);
      expect(f.quota!.limit, 1);
      expect(f.quota!.isPremium, isFalse);
    });

    test('Pro: 15 al día', () async {
      await world(usedToday: 15);
      final f = failureOf(await send('hola'))!;
      expect(f.type, CoachFailureType.quotaExceeded);
      expect(f.quota!.limit, 15);
    });
  });

  group('conversación', () {
    setUp(() => world());

    test('equipo de tres agentes', () async {
      final r = await sl<GetCoachTeam>()(const NoParams());
      final team = (r as Ok<List<CoachAgent>>).value;
      expect(team.map((a) => a.name), [
        'Mateo Restrepo',
        'Valentina Ríos',
        'Tomás Herrera',
      ]);
      expect(team.first.initial, 'M');
    });

    test(
      'primera vez sin estilo; al elegirlo saluda con sugerencias',
      () async {
        final open = await sl<OpenConversation>()(CoachAgent.coachId);
        expect((open as Ok).value.style, isNull);

        final r = await sl<ChooseCoachStyle>()(
          const ChooseCoachStyleParams(
            CoachAgent.coachId,
            CoachStyle.motivator,
          ),
        );
        final greeting = (r as Ok<CoachMessage>).value;
        expect(greeting.text, startsWith('¡Vamos!'));
        expect(greeting.contentType, CoachContentType.suggestions);

        final again = await sl<OpenConversation>()(CoachAgent.coachId);
        expect((again as Ok).value.style, CoachStyle.motivator);
      },
    );

    test('borrar historial (y su error)', () async {
      await send('hola');
      expect(await sl<ClearCoachHistory>()(CoachAgent.coachId), isA<Ok>());
      final r = await sl<OpenConversation>()(CoachAgent.coachId);
      expect((r as Ok).value.messages, isEmpty);

      coachRemote.failDelete = true;
      final failed = await sl<ClearCoachHistory>()(CoachAgent.coachId);
      expect(
        ((failed as Err).failure as CoachFailure).type,
        CoachFailureType.deleteFailed,
      );
    });

    test('no disponible al abrir', () async {
      coachRemote.offline = true;
      final r = await sl<OpenConversation>()(CoachAgent.coachId);
      expect(
        ((r as Err).failure as CoachFailure).type,
        CoachFailureType.offline,
      );
    });
  });

  group('contexto', () {
    test('Pro y la sesión de hoy; con id, esa sesión', () async {
      await world();
      final ctx = await sl<ReadCoachContext>()(CoachOrigin.home, null);
      expect(ctx.premium, isTrue);
      expect(ctx.origin, CoachOrigin.home);
      expect(ctx.session!.id, 'sesion-hoy');

      final week = await sl<GoalsRepository>().getWeekSessions();
      final other = (week as Ok<List<PlannedSession>>).value.last;
      final byId = await sl<ReadCoachContext>()(CoachOrigin.session, other.id);
      expect(byId.session!.id, other.id);
    });
  });

  group('propuestas', () {
    PlanAdjustmentProposal proposal(
      PlanAdjustmentKind kind, {
      DateTime? newDate,
    }) => PlanAdjustmentProposal(
      id: 'p-1',
      kind: kind,
      sessionId: 'sesion-hoy',
      plannedTss: 210,
      proposedTss: kind == PlanAdjustmentKind.soften ? 158 : 210,
      proposedMinutes: kind == PlanAdjustmentKind.soften ? 45 : null,
      newDate: newDate,
      explanation: 'x',
    );

    Future<PlannedSession> today() async =>
        ((await sl<GoalsRepository>().getSession('sesion-hoy')) as Ok).value
            as PlannedSession;

    test(
      'aceptar «suavizar» cambia carga y duración y avisa al plan',
      () async {
        await world();
        final changed = sl<GoalsRepository>().sessionChanges.first;
        final r = await sl<AcceptPlanProposal>()(
          ProposalParams(
            CoachAgent.coachId,
            proposal(PlanAdjustmentKind.soften),
          ),
        );
        expect((r as Ok).value.status, ProposalStatus.applied);
        expect((await changed).tss, 158);
        final s = await today();
        expect(s.minutes, 45);
        expect(s.blocks.fold<int>(0, (a, b) => a + b.minutes), 45);
      },
    );

    test('mover no pide Pro', () async {
      await world(pro: false);
      final before = await today();
      final next = before.date.add(const Duration(days: 1));
      final r = await sl<AcceptPlanProposal>()(
        ProposalParams(
          CoachAgent.coachId,
          proposal(PlanAdjustmentKind.move, newDate: next),
        ),
      );
      expect(r, isA<Ok>());
      expect((await today()).date, next);
    });

    test('descansar omite la sesión', () async {
      await world();
      await sl<AcceptPlanProposal>()(
        ProposalParams(CoachAgent.coachId, proposal(PlanAdjustmentKind.rest)),
      );
      expect((await today()).status, SessionStatus.skipped);
    });

    test('si el plan no se puede guardar: applyFailed', () async {
      await world(failSaves: true);
      final r = await sl<AcceptPlanProposal>()(
        ProposalParams(CoachAgent.coachId, proposal(PlanAdjustmentKind.soften)),
      );
      expect(
        ((r as Err).failure as CoachFailure).type,
        CoachFailureType.applyFailed,
      );
    });

    test('rechazar no toca el plan', () async {
      await world();
      final r = await sl<RejectPlanProposal>()(
        ProposalParams(CoachAgent.coachId, proposal(PlanAdjustmentKind.soften)),
      );
      expect((r as Ok).value.status, ProposalStatus.rejected);
      expect((await today()).tss, 210);
    });
  });

  group('modelos', () {
    test(
      'trozos JSON (snake_case) → eventos; tipos desconocidos se ignoran',
      () {
        final card = CoachReplyChunkModel.fromJson({
          'type': 'card',
          'card': {
            'type': 'proposal',
            'proposal': {
              'id': 'p',
              'kind': 'soften',
              'session_id': 's',
              'planned_tss': 68,
              'proposed_tss': 52,
              'explanation': 'x',
            },
          },
        }).toEvent();
        expect(
          ((card! as CoachReplyCard).card as CoachProposalCard)
              .proposal
              .plannedTss,
          68,
        );
        expect(
          CoachReplyChunkModel.fromJson({'type': 'algo_nuevo'}).toEvent(),
          isNull,
        );
        final done = const CoachReplyChunkModel.delta('hola').toJson();
        expect(done['type'], 'delta');
      },
    );
  });
}
