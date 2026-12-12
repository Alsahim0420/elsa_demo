import 'package:app_elsa_360/features/clubs/domain/entities/club.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_content.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_failure.dart';
import 'package:app_elsa_360/features/clubs/domain/validators/club_validators.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_actions/club_actions_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_chat/club_chat_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_content_form/club_content_form_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_detail/club_detail_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_form/club_form_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_members/club_members_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/club_search/club_search_bloc.dart';
import 'package:app_elsa_360/features/clubs/presentation/bloc/my_clubs/my_clubs_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'clubs_test_helpers.dart';

void main() {
  late ClubsWorld w;
  setUp(() => w = ClubsWorld());

  List<String> names(List<Club> all) => [for (final c in all) c.name];

  group('MyClubsBloc', () {
    test('carga mis clubes, sugeridos y el reto activo', () async {
      final s = await w.openMine(w.mine());
      expect(names(s.mine), [
        'Elsa Club',
        'Grupeta La Calera',
        'Club Ciclístico Sabana',
      ]);
      expect(names(s.suggested), contains('Trail Andes'));
      expect(s.activeChallenge?.id, 'h-16000');
    });

    test('unirse y salir se ven en las dos listas', () async {
      final bloc = w.mine();
      await w.openMine(bloc);
      final actions = w.actions();
      final uci = await w.club(ClubsFake.uciId);

      final joined = until(bloc.stream, (s) => s.mine.length == 4);
      actions.add(ClubJoinRequested(uci));
      final s = await joined;
      expect(names(s.suggested), isNot(contains(uci.name)));

      final elsa = await w.club(ClubsFake.elsaId);
      final left = until(bloc.stream, (s) => s.mine.length == 3);
      actions.add(ClubLeft(elsa));
      final after = await left;
      expect(names(after.mine), isNot(contains('Elsa Club')));
      // Su reto ya no es mío.
      expect(after.activeChallenge, isNull);
    });

    test('salir falla: el club vuelve a su sitio', () async {
      final bloc = w.mine();
      await w.openMine(bloc);
      final elsa = await w.club(ClubsFake.elsaId);
      w.remote.failSaves = true;
      final out = until(bloc.stream, (s) => s.mine.length == 2);
      final notice = w.act(w.actions(), ClubLeft(elsa));
      await out;
      expect((await notice).notice, ClubNotice.actionFailed);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.mine.first.name, 'Elsa Club');
    });

    test('error y reintento; un refresco fallido no borra la lista', () async {
      final bloc = w.mine();
      w.remote.failLoads = true;
      expect((await w.openMine(bloc)).status, MyClubsStatus.failure);
      w.remote.failLoads = false;
      await w.openMine(bloc);
      w.remote.failLoads = true;
      final failed = until(bloc.stream, (s) => s.refreshFailedId == 1);
      bloc.add(const MyClubsRefreshed());
      final s = await failed;
      expect(s.status, MyClubsStatus.ready);
      expect(s.mine, hasLength(3));
    });
  });

  group('ClubSearchBloc', () {
    Future<ClubSearchState> run(ClubSearchBloc bloc, ClubSearchEvent e) {
      final wait = until(
        bloc.stream.skip(1),
        (s) =>
            s.status != ClubSearchStatus.loading && s.more != ClubMore.loading,
      );
      bloc.add(e);
      return wait;
    }

    test('busca sin tildes, filtra por deporte y queda vacío', () async {
      final bloc = w.search();
      await run(bloc, const ClubSearchStarted());
      var s = await run(bloc, const ClubSearchQueryChanged('medellin'));
      expect(s.clubs, isNotEmpty);
      expect(
        s.clubs.every((c) => '${c.name}${c.city}'.contains('Medellín')),
        isTrue,
      );
      s = await run(bloc, const ClubSearchSportChanged(ClubSport.running));
      expect(s.clubs.every((c) => c.sport == ClubSport.running), isTrue);
      s = await run(bloc, const ClubSearchQueryChanged('zzz'));
      expect(s.clubs, isEmpty);
      expect(s.hasMore, isFalse);
    });

    test('páginas: suma sin repetir, falla y se reintenta', () async {
      final bloc = w.search();
      var s = await run(bloc, const ClubSearchStarted());
      expect(s.clubs, hasLength(10));
      w.remote.failMore = true;
      s = await run(bloc, const ClubSearchMoreRequested());
      expect(s.more, ClubMore.failure);
      expect(s.clubs, hasLength(10));
      w.remote.failMore = false;
      s = await run(bloc, const ClubSearchMoreRequested());
      expect({for (final c in s.clubs) c.id}, hasLength(20));
      s = await run(bloc, const ClubSearchMoreRequested());
      expect(s.hasMore, isFalse);
    });

    test('«fallar» da error', () async {
      final bloc = w.search();
      await run(bloc, const ClubSearchStarted());
      final s = await run(
        bloc,
        const ClubSearchQueryChanged(ClubsFake.failWord),
      );
      expect(s.status, ClubSearchStatus.failure);
    });
  });

  group('ClubDetailBloc', () {
    test('secciones: cada una se carga al abrirla', () async {
      final bloc = w.detail();
      final s = await w.openDetail(bloc, ClubsFake.elsaId);
      expect(s.events, hasLength(2));
      expect(s.statusOf(ClubSection.challenges), ClubSectionStatus.idle);

      final ready = until(
        bloc.stream,
        (s) => s.statusOf(ClubSection.challenges) == ClubSectionStatus.ready,
      );
      bloc.add(const ClubSectionSelected(ClubSection.challenges));
      expect((await ready).challenges, hasLength(3));
    });

    test('destacados por páginas', () async {
      final bloc = w.detail();
      final s = await w.openDetail(
        bloc,
        ClubsFake.elsaId,
        section: ClubSection.highlights,
      );
      expect(s.highlights, hasLength(10));
      expect(s.highlights.first.pinned, isTrue);
      final more = until(bloc.stream, (s) => s.cursor == null);
      bloc.add(const ClubHighlightsMoreRequested());
      expect((await more).highlights, hasLength(13));
    });

    test('privado: no carga contenido; solicitar y cancelar', () async {
      final bloc = w.detail();
      final s = await w.openDetail(bloc, ClubsFake.trailId);
      expect(s.statusOf(ClubSection.events), ClubSectionStatus.idle);
      final actions = w.actions();

      final asked = until(
        bloc.stream,
        (s) => s.club!.standing == ClubStanding.requested,
      );
      actions.add(ClubJoinRequested(s.club!));
      final after = await asked;
      await Future<void>.delayed(const Duration(milliseconds: 5));
      // Sin aviso aparte: lo dice la pantalla.
      expect(actions.state.noticeId, 0);

      final cancelled = until(
        bloc.stream,
        (s) => s.club!.standing == ClubStanding.none,
      );
      final notice = w.act(actions, ClubRequestCancelled(after.club!));
      await cancelled;
      expect((await notice).notice, ClubNotice.requestCancelled);
    });

    test('aprobar: la solicitud sale y el conteo sube', () async {
      final bloc = w.detail();
      final ready = until(bloc.stream, (s) => s.requests.length == 2);
      bloc.add(const ClubDetailStarted(ClubsFake.caleraId));
      final s = await ready;
      final notice = await w.act(
        w.actions(),
        ClubRequestAnswered(s.club!, s.requests.first, accept: true),
      );
      expect(notice.notice, ClubNotice.requestAccepted);
      expect(notice.name, 'Carlos Mejía');
      expect(bloc.state.requests, hasLength(1));
      expect(bloc.state.club!.memberCount, 13);
    });

    test('rechazar falla: la solicitud vuelve', () async {
      final bloc = w.detail();
      final ready = until(bloc.stream, (s) => s.requests.length == 2);
      bloc.add(const ClubDetailStarted(ClubsFake.caleraId));
      final s = await ready;
      final gone = until(bloc.stream, (s) => s.requests.length == 1);
      final notice = w.act(
        w.actions(),
        ClubRequestAnswered(s.club!, s.requests.last, accept: false),
      );
      await gone;
      expect((await notice).notice, ClubNotice.actionFailed);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.requests, hasLength(2));
      expect(bloc.state.club!.pendingRequests, 2);
    });

    test('club que ya no existe, error y reintento', () async {
      expect(
        (await w.openDetail(w.detail(), ClubsFake.goneId)).status,
        ClubDetailStatus.gone,
      );
      final bloc = w.detail();
      w.remote.failLoads = true;
      expect(
        (await w.openDetail(bloc, ClubsFake.elsaId)).status,
        ClubDetailStatus.failure,
      );
      w.remote.failLoads = false;
      expect(
        (await w.openDetail(bloc, ClubsFake.elsaId)).status,
        ClubDetailStatus.ready,
      );
    });

    test('eliminar cierra el club', () async {
      final bloc = w.detail();
      final s = await w.openDetail(bloc, ClubsFake.caleraId);
      final deleted = until(
        bloc.stream,
        (s) => s.status == ClubDetailStatus.deleted,
      );
      final notice = w.act(w.actions(), ClubDeleted(s.club!));
      await deleted;
      expect((await notice).notice, ClubNotice.deleted);
    });
  });

  group('ClubActionsBloc', () {
    test('unirse a uno que falla: avisa y vuelve a como estaba', () async {
      final c = await w.club(ClubsFake.joinFailsId);
      final s = await w.act(w.actions(), ClubJoinRequested(c));
      expect(s.notice, ClubNotice.actionFailed);
      expect((await w.club(c.id)).standing, ClubStanding.none);
    });

    test('límite del plan: pide Premium y, al aceptar, entra', () async {
      final actions = w.actions();
      await w.act(actions, ClubJoinRequested(await w.club(ClubsFake.uciId)));
      final other = await w.club('c-x1');
      final s = await w.act(actions, ClubJoinRequested(other));
      expect(s.notice, ClubNotice.planLimit);
      expect(s.club?.id, other.id);
      final joined = await w.act(actions, ClubPremiumAccepted(s.club!));
      expect(joined.notice, ClubNotice.joined);
      expect((await w.club(other.id)).isMember, isTrue);
    });

    test('invitar da el enlace; sin conexión lo dice', () async {
      final c = await w.club(ClubsFake.elsaId);
      final s = await w.act(w.actions(), ClubInviteRequested(c));
      expect(s.notice, ClubNotice.invited);
      expect(s.link, endsWith(c.id));
      w.remote.offline = true;
      final off = await w.act(w.actions(), ClubInviteRequested(c));
      expect(off.notice, ClubNotice.offline);
    });

    test('«Voy» y «Participar» llegan al club, y se revierten', () async {
      final bloc = w.detail();
      final s = await w.openDetail(bloc, ClubsFake.elsaId);
      final e = s.events.first;
      final going = until(
        bloc.stream,
        (s) => s.events.first.attendance == ClubAttendance.going,
      );
      w.remote.failSaves = true;
      final notice = w.act(
        w.actions(),
        ClubEventAnswered(e, ClubAttendance.going),
      );
      expect((await going).events.first.attendeeCount, e.attendeeCount + 1);
      await notice;
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.events.first.attendance, ClubAttendance.none);
      expect(bloc.state.events.first.attendeeCount, e.attendeeCount);
    });
  });

  group('ClubMembersBloc', () {
    Future<ClubMembersState> open(ClubMembersBloc bloc, String id) {
      final wait = until(
        bloc.stream,
        (s) => s.status != ClubMembersStatus.loading,
      );
      bloc.add(ClubMembersStarted(id));
      return wait;
    }

    test('busca, hace administrador y ya puedo salir', () async {
      final bloc = w.members();
      final s = await open(bloc, ClubsFake.caleraId);
      expect(s.members.first.isAdmin, isTrue);
      expect(s.club!.isSoleAdmin, isTrue);

      final found = until(
        bloc.stream.skip(1),
        (s) => s.status == ClubMembersStatus.ready && s.query == 'ana',
      );
      bloc.add(const ClubMembersQueryChanged('ana'));
      final ana = (await found).members.firstWhere(
        (m) => m.person.name == 'Ana Restrepo',
      );
      final notice = await w.act(
        w.actions(),
        ClubRoleChanged(bloc.state.club!, ana, ClubRole.admin),
      );
      expect(notice.notice, ClubNotice.madeAdmin);
      expect(
        bloc.state.members
            .firstWhere((m) => m.person.id == ana.person.id)
            .isAdmin,
        isTrue,
      );
      expect(bloc.state.club!.isSoleAdmin, isFalse);
    });

    test('expulsar: se va al instante y vuelve si falla', () async {
      final bloc = w.members();
      final s = await open(bloc, ClubsFake.sabanaId);
      final target = s.members.firstWhere((m) => !m.isAdmin);
      bool there(ClubMembersState s) =>
          s.members.any((m) => m.person.id == target.person.id);
      w.remote.failSaves = true;
      final out = until(bloc.stream, (s) => !there(s));
      final notice = w.act(w.actions(), ClubMemberRemoved(s.club!, target));
      await out;
      expect((await notice).notice, ClubNotice.actionFailed);
      await Future<void>.delayed(Duration.zero);
      expect(there(bloc.state), isTrue);

      w.remote.failSaves = false;
      final ok = await w.act(
        w.actions(),
        ClubMemberRemoved(bloc.state.club!, target),
      );
      expect(ok.notice, ClubNotice.memberRemoved);
      expect(there(bloc.state), isFalse);
    });
  });

  group('Formularios', () {
    test('crear: errores tras el primer intento, nombre repetido y '
        'creado', () async {
      final bloc = w.form();
      final editing = until(
        bloc.stream,
        (s) => s.status == ClubFormStatus.editing,
      );
      bloc.add(const ClubFormStarted(null));
      expect((await editing).dirty, isFalse);

      final errors = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const ClubFormSubmitted());
      expect((await errors).nameError, ClubFieldError.empty);

      const d = ClubDraft(
        name: 'Elsa Club',
        description: 'Rodamos',
        city: 'Cali',
        visibility: ClubVisibility.private,
      );
      final taken = until(bloc.stream, (s) => s.failure != null);
      bloc
        ..add(const ClubFormChanged(d))
        ..add(const ClubFormSubmitted());
      final s = await taken;
      expect(s.failure, const ClubFailure(ClubFailureType.nameTaken));
      expect(s.dirty, isTrue);

      final saved = until(bloc.stream, (s) => s.status == ClubFormStatus.saved);
      bloc
        ..add(ClubFormChanged(d.copyWith(name: 'Pedal Sur')))
        ..add(const ClubFormSubmitted());
      final done = await saved;
      expect(done.club!.isSoleAdmin, isTrue);
      expect(done.club!.isPrivate, isTrue);
      expect(done.dirty, isFalse);
    });

    test('editar parte de los datos y se ve en las listas', () async {
      final mine = w.mine();
      await w.openMine(mine);
      final bloc = w.form();
      final editing = until(
        bloc.stream,
        (s) => s.status == ClubFormStatus.editing,
      );
      bloc.add(const ClubFormStarted(ClubsFake.sabanaId));
      final s = await editing;
      expect(s.draft.name, 'Club Ciclístico Sabana');
      final saved = until(bloc.stream, (s) => s.status == ClubFormStatus.saved);
      bloc
        ..add(ClubFormChanged(s.draft.copyWith(name: 'Sabana Cycling')))
        ..add(const ClubFormSubmitted());
      await saved;
      await Future<void>.delayed(Duration.zero);
      expect(names(mine.state.mine), contains('Sabana Cycling'));
    });

    test('logo: todavía no disponible', () async {
      final bloc = w.form();
      final failed = until(bloc.stream, (s) => s.logoFailedId == 1);
      bloc.add(const ClubFormLogoRequested());
      expect((await failed).draft.logoUrl, isNull);
    });

    test('crear un evento lo suma al club', () async {
      final detail = w.detail();
      await w.openDetail(detail, ClubsFake.caleraId);
      final bloc = w.contentForm();
      bloc
        ..add(
          const ClubContentFormStarted(
            ClubContentKind.event,
            ClubsFake.caleraId,
          ),
        )
        ..add(const ClubContentFormSubmitted());
      final s = await until(bloc.stream, (s) => s.showErrors);
      expect(s.errors.keys, {
        ClubContentField.name,
        ClubContentField.when,
        ClubContentField.place,
      });
      final saved = until(
        bloc.stream,
        (s) => s.status == ClubContentFormStatus.saved,
      );
      bloc
        ..add(
          const ClubContentFieldsChanged(
            ClubContentFields(
              name: 'Subida a Patios',
              when: '13/12/2026, 06:00',
              place: 'Parque Simón Bolívar',
            ),
          ),
        )
        ..add(const ClubContentFormSubmitted());
      await saved;
      await Future<void>.delayed(Duration.zero);
      expect(detail.state.events.single.name, 'Subida a Patios');
    });

    test('reto y destacado; la foto pide elegir una', () async {
      final detail = w.detail();
      await w.openDetail(
        detail,
        ClubsFake.caleraId,
        section: ClubSection.challenges,
      );
      final challenge = w.contentForm();
      var saved = until(
        challenge.stream,
        (s) => s.status == ClubContentFormStatus.saved,
      );
      challenge
        ..add(
          const ClubContentFormStarted(
            ClubContentKind.challenge,
            ClubsFake.caleraId,
          ),
        )
        ..add(
          const ClubContentFieldsChanged(
            ClubContentFields(
              description: 'Sumemos',
              when: '01/01/2027 a 31/01/2027',
              goal: '5.000 m',
              metric: ClubChallengeMetric.elevation,
            ),
          ),
        )
        ..add(const ClubContentFormSubmitted());
      await saved;
      await Future<void>.delayed(Duration.zero);
      expect(detail.state.challenges.single.groupGoal, 5000);

      final highlight = w.contentForm();
      const photo = ClubContentFields(
        description: 'Salimos a las 6',
        highlight: ClubHighlightKind.photo,
        pinned: true,
      );
      final errors = until(highlight.stream, (s) => s.showErrors);
      highlight
        ..add(
          const ClubContentFormStarted(
            ClubContentKind.highlight,
            ClubsFake.caleraId,
          ),
        )
        ..add(const ClubContentFieldsChanged(photo))
        ..add(const ClubContentFormSubmitted());
      expect((await errors).errors.keys, {ClubContentField.media});
      saved = until(
        highlight.stream,
        (s) => s.status == ClubContentFormStatus.saved,
      );
      highlight
        ..add(
          ClubContentFieldsChanged(
            photo.copyWith(highlight: ClubHighlightKind.text),
          ),
        )
        ..add(const ClubContentFormSubmitted());
      await saved;
      await Future<void>.delayed(Duration.zero);
      expect(detail.state.highlights.single.pinned, isTrue);
    });
  });

  group('ClubChatBloc', () {
    Future<ClubChatBloc> open(String id) async {
      final bloc = w.chat();
      final ready = until(bloc.stream, (s) => s.status == ClubChatStatus.ready);
      bloc.add(ClubChatStarted(id));
      await ready;
      return bloc;
    }

    test('envía al instante; si falla, deja reintentar', () async {
      final bloc = await open(ClubsFake.elsaId);
      w.remote.failSaves = true;
      final failed = until(
        bloc.stream,
        (s) => s.entries.last.status == ClubSendStatus.failed,
      );
      bloc.add(const ClubMessageSent(' Voy '));
      final s = await failed;
      expect(s.entries, hasLength(3));
      expect(s.entries.last.message.text, 'Voy');

      w.remote.failSaves = false;
      final sent = until(
        bloc.stream,
        (s) => s.entries.last.status == ClubSendStatus.sent,
      );
      bloc.add(ClubMessageRetried(s.entries.last.message.id));
      expect((await sent).entries, hasLength(3));
    });

    test('al salir del club ya no se puede escribir', () async {
      final bloc = await open(ClubsFake.elsaId);
      final left = until(bloc.stream, (s) => s.left);
      w.actions().add(ClubLeft(await w.club(ClubsFake.elsaId)));
      await left;
    });
  });
}
