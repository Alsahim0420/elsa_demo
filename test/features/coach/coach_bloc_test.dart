import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/coach/data/datasources/fake_coach_remote_data_source.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_agent.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_card.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_failure.dart';
import 'package:app_elsa_360/features/coach/domain/entities/coach_message.dart';
import 'package:app_elsa_360/features/coach/domain/entities/plan_adjustment.dart';
import 'package:app_elsa_360/features/coach/presentation/bloc/coach_chat/coach_chat_bloc.dart';
import 'package:app_elsa_360/features/coach/presentation/bloc/coach_team/coach_team_bloc.dart';
import 'package:app_elsa_360/features/goals/data/datasources/fake_goals_remote_data_source.dart';
import 'package:app_elsa_360/features/goals/domain/entities/session.dart';
import 'package:app_elsa_360/features/goals/domain/repositories/goals_repository.dart';
import 'package:app_elsa_360/features/billing/data/datasources/fake_billing_data_sources.dart';
import 'package:app_elsa_360/features/billing/domain/repositories/billing_repository.dart';
import 'package:app_elsa_360/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';
import '../goals/goals_test_helpers.dart';

/// `CoachChatBloc` y `CoachTeamBloc` con el repositorio real y el simulador
/// sin pausas. La espera se crea antes de enviar el evento.
void main() {
  late FakeCoachRemoteDataSource coachRemote;
  late FakeGoalsRemoteDataSource goalsRemote;

  Future<void> world({
    bool pro = true,
    Duration latency = Duration.zero,
    bool failSaves = false,
    int usedToday = 0,
  }) async {
    coachRemote = FakeCoachRemoteDataSource(
      latency: latency,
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

  /// Abre la conversación con Mateo y elige el estilo.
  Future<CoachChatBloc> open({bool chooseStyle = true}) async {
    final bloc = sl<CoachChatBloc>();
    addTearDown(bloc.close);
    final ready = until(bloc.stream, (s) => s.status == CoachChatStatus.ready);
    bloc.add(const CoachChatStarted(CoachAgent.coachId));
    await ready;
    if (chooseStyle) {
      final chosen = until(bloc.stream, (s) => !s.pickingStyle);
      bloc
        ..add(const CoachStyleSelected(CoachStyle.technical))
        ..add(const CoachStyleConfirmed());
      await chosen;
    }
    return bloc;
  }

  /// Envía [text] y espera a que termine la respuesta.
  Future<CoachChatState> sendAndWait(CoachChatBloc bloc, String text) async {
    final done = until(
      bloc.stream,
      (s) => !s.replying && s.messages.any((m) => m.text == text),
    );
    bloc.add(CoachMessageSent(text));
    return done;
  }

  PlanAdjustmentProposal? proposalIn(CoachChatState s) {
    for (final m in s.messages.reversed) {
      if (m.card case CoachProposalCard(:final proposal)) return proposal;
    }
    return null;
  }

  test('Tu equipo: carga los tres agentes', () async {
    await world();
    final bloc = sl<CoachTeamBloc>();
    addTearDown(bloc.close);
    final ready = until(bloc.stream, (s) => s.status == CoachTeamStatus.ready);
    bloc.add(const CoachTeamStarted());
    expect((await ready).agents.length, 3);
  });

  test(
    'primera vez: selector de estilo, sin poder enviar hasta elegir',
    () async {
      await world();
      final bloc = await open(chooseStyle: false);
      expect(bloc.state.pickingStyle, isTrue);
      expect(bloc.state.canSend, isFalse);

      final chosen = until(bloc.stream, (s) => !s.pickingStyle);
      bloc
        ..add(const CoachStyleSelected(CoachStyle.motivator))
        ..add(const CoachStyleConfirmed());
      final s = await chosen;
      expect(s.style, CoachStyle.motivator);
      expect(s.messages.single.role, CoachRole.coach);
      expect(s.canSend, isTrue);
    },
  );

  test(
    'respuesta completa: el mensaje se ve al instante y llega entera',
    () async {
      await world();
      final bloc = await open();

      final shown = until(
        bloc.stream,
        (s) =>
            s.messages.lastOrNull?.role == CoachRole.user &&
            s.messages.last.status == CoachMessageStatus.sending,
      );
      final streaming = until(
        bloc.stream,
        (s) => s.reply == CoachReplyPhase.streaming,
      );
      final done = until(
        bloc.stream,
        (s) =>
            !s.replying &&
            s.messages.last.role == CoachRole.coach &&
            s.messages.last.status == CoachMessageStatus.done,
      );
      bloc.add(const CoachMessageSent('¿Cómo voy esta semana?'));

      expect((await shown).reply, CoachReplyPhase.waiting);
      await streaming;
      final s = await done;
      expect(
        s.messages.last.text,
        contains('rodaje suave de 60 min en zona 2'),
      );
      expect(
        s.messages.firstWhere((m) => m.role == CoachRole.user).status,
        CoachMessageStatus.done,
      );
      expect(s.quota!.used, 1);
    },
  );

  test('no se envía vacío ni mientras responde', () async {
    await world(latency: const Duration(milliseconds: 20));
    final bloc = await open();
    final count = bloc.state.messages.length;
    bloc.add(const CoachMessageSent('   '));
    await pumpEventQueue();
    expect(bloc.state.messages.length, count);

    final replying = until(bloc.stream, (s) => s.replying);
    bloc.add(const CoachMessageSent('uno'));
    await replying;
    bloc.add(const CoachMessageSent('dos'));
    await pumpEventQueue();
    expect(bloc.state.messages.where((m) => m.text == 'dos'), isEmpty);
    final done = until(bloc.stream, (s) => !s.replying);
    await done;
  });

  test(
    'error a mitad: se quita la respuesta parcial y «Reenviar» la completa',
    () async {
      await world();
      final bloc = await open();
      final failed = until(bloc.stream, (s) => s.failure != null);
      bloc.add(const CoachMessageSent('error'));
      var s = await failed;
      expect(s.failure!.type, CoachFailureType.interrupted);
      expect(s.messages.last.role, CoachRole.user);
      expect(s.messages.last.status, CoachMessageStatus.failed);
      expect(s.failedMessageId, s.messages.last.id);
      expect(s.replying, isFalse);

      // Al reenviar llega completa, sin duplicar el mensaje.
      final again = until(
        bloc.stream,
        (x) =>
            !x.replying &&
            x.messages.last.role == CoachRole.coach &&
            x.messages.last.status == CoachMessageStatus.done,
      );
      bloc.add(const CoachRetryRequested());
      s = await again;
      expect(s.failure, isNull);
      expect(s.messages.where((m) => m.text == 'error').length, 1);
      expect(s.messages.last.text, contains('últimas sesiones'));
    },
  );

  test('reenviar tras quedar sin conexión', () async {
    await world();
    final bloc = await open();
    coachRemote.offline = true;
    final failed = until(bloc.stream, (s) => s.failure != null);
    bloc.add(const CoachMessageSent('¿Cómo voy?'));
    final s = await failed;
    expect(s.failure!.type, CoachFailureType.offline);
    // «No disponible» no ofrece reenviar.
    expect(s.failure!.canRetry, isFalse);
    bloc.add(const CoachRetryRequested());
    await pumpEventQueue();
    expect(bloc.state.failure, isNotNull);
  });

  test('rechazado: el mensaje queda rechazado, sin reenviar', () async {
    await world();
    final bloc = await open();
    final failed = until(bloc.stream, (s) => s.failure != null);
    bloc.add(const CoachMessageSent('algo prohibido'));
    final s = await failed;
    expect(s.failure!.type, CoachFailureType.rejected);
    expect(s.messages.last.status, CoachMessageStatus.rejected);
  });

  test('detener: corta la respuesta y deja lo que llegó', () async {
    await world(latency: const Duration(milliseconds: 20));
    final bloc = await open();
    final streaming = until(
      bloc.stream,
      (s) => s.reply == CoachReplyPhase.streaming,
    );
    bloc.add(const CoachMessageSent('¿Cómo voy esta semana?'));
    await streaming;

    final stopped = until(bloc.stream, (s) => !s.replying);
    bloc.add(const CoachReplyCancelled());
    final s = await stopped;
    final reply = s.messages.last;
    expect(reply.status, CoachMessageStatus.cancelled);
    final partial = reply.text;
    expect(partial, isNotEmpty);

    // No llegan más trozos.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(bloc.state.messages.last.text, partial);
    expect(bloc.state.canSend, isTrue);
  });

  test('cerrar el bloc cancela la respuesta en curso', () async {
    await world(latency: const Duration(milliseconds: 20));
    final bloc = await open();
    final streaming = until(
      bloc.stream,
      (s) => s.reply == CoachReplyPhase.streaming,
    );
    bloc.add(const CoachMessageSent('¿Cómo voy esta semana?'));
    await streaming;
    await bloc.close();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(bloc.isClosed, isTrue);
  });

  test('cupo agotado en Freemium y se compra Pro', () async {
    await world(pro: false);
    final bloc = await open();
    var s = await sendAndWait(bloc, '¿Cómo voy?');
    expect(s.quota!.exhausted, isTrue);
    expect(s.quotaExhausted, isTrue);
    expect(s.canSend, isFalse);

    final premium = until(
      bloc.stream,
      (x) => x.notice == CoachNotice.premiumStarted,
    );
    bloc.add(const CoachProUnlocked());
    s = await premium;
    expect(s.quota!.limit, 15);
    expect(s.canSend, isTrue);
  });

  test('Pro: con el último mensaje del día se agota el cupo', () async {
    await world(usedToday: 14);
    final bloc = await open();
    expect(bloc.state.quota!.remaining, 1);
    await sendAndWait(bloc, 'uno');
    expect(bloc.state.quotaExhausted, isTrue);
    expect(bloc.state.quota!.isPremium, isTrue);
  });

  test('aceptar una propuesta cambia el plan; rechazar no', () async {
    await world();
    final bloc = await open();
    var s = await sendAndWait(bloc, 'Dormí mal, ¿puedo suavizar?');
    final p = proposalIn(s)!;
    expect(p.status, ProposalStatus.pending);

    final changed = sl<GoalsRepository>().sessionChanges.first;
    final applied = until(
      bloc.stream,
      (x) => proposalIn(x)?.status == ProposalStatus.applied,
    );
    bloc.add(CoachProposalAccepted(p.id));
    s = await applied;
    expect(s.notice, CoachNotice.softened);
    expect((await changed).minutes, 45);

    // Otra propuesta, rechazada.
    s = await sendAndWait(bloc, 'Quiero descansar');
    final rest = proposalIn(s)!;
    final rejected = until(
      bloc.stream,
      (x) => proposalIn(x)?.status == ProposalStatus.rejected,
    );
    bloc.add(CoachProposalRejected(rest.id));
    await rejected;
    final today = await sl<GoalsRepository>().getSession('sesion-hoy');
    expect(
      ((today as Ok).value as PlannedSession).status,
      SessionStatus.planned,
    );
  });

  test('si no se puede aplicar: la propuesta queda en error', () async {
    await world(failSaves: true);
    final bloc = await open();
    final s = await sendAndWait(bloc, 'suavizar');
    final p = proposalIn(s)!;
    final failed = until(
      bloc.stream,
      (x) => proposalIn(x)?.status == ProposalStatus.failed,
    );
    bloc.add(CoachProposalAccepted(p.id));
    await failed;
  });

  test('receta sin Pro abre «Recetas a tu medida»', () async {
    await world(pro: false);
    final bloc = await open();
    final before = bloc.state.upsellId;
    final s = await sendAndWait(bloc, 'Dame una receta');
    expect(s.upsellId, before + 1);
  });

  test('borrar historial: vuelve al selector; con error, avisa', () async {
    await world();
    final bloc = await open();
    await sendAndWait(bloc, 'hola');

    coachRemote.failDelete = true;
    final failed = until(
      bloc.stream,
      (s) => s.deleteStatus == CoachDeleteStatus.failed,
    );
    bloc.add(const CoachHistoryCleared());
    await failed;
    expect(bloc.state.messages, isNotEmpty);

    coachRemote.failDelete = false;
    final cleared = until(
      bloc.stream,
      (s) => s.notice == CoachNotice.historyCleared,
    );
    bloc.add(const CoachHistoryCleared());
    final s = await cleared;
    expect(s.messages, isEmpty);
    expect(s.pickingStyle, isTrue);
    expect(s.style, isNull);
  });

  test('no disponible al abrir: «Reintentar» carga', () async {
    await world();
    coachRemote.offline = true;
    final bloc = sl<CoachChatBloc>();
    addTearDown(bloc.close);
    final failed = until(
      bloc.stream,
      (s) => s.status == CoachChatStatus.loadFailed,
    );
    bloc.add(const CoachChatStarted(CoachAgent.coachId));
    await failed;

    coachRemote.offline = false;
    final ready = until(bloc.stream, (s) => s.status == CoachChatStatus.ready);
    bloc.add(const CoachChatReloaded());
    await ready;
  });
}
