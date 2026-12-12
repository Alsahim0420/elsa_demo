import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/core/widgets/widgets.dart';
import 'package:app_elsa_360/features/clubs/data/datasources/clubs_exception.dart';
import 'package:app_elsa_360/features/clubs/data/models/club_models.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_change.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_content.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_failure.dart';
import 'package:app_elsa_360/features/clubs/domain/entities/club_member.dart';
import 'package:app_elsa_360/features/clubs/domain/services/club_permissions.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/change_member_role.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/create_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/delete_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/leave_club.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/remove_club_member.dart';
import 'package:app_elsa_360/features/clubs/domain/usecases/update_club.dart';
import 'package:app_elsa_360/features/clubs/domain/validators/club_validators.dart';
import 'package:app_elsa_360/features/clubs/presentation/widgets/club_texts.dart';
import 'package:app_elsa_360/features/goals/domain/usecases/start_premium.dart';
import 'package:flutter_test/flutter_test.dart';

import 'clubs_test_helpers.dart';

const s = AppStringsEs();

Club club({
  ClubVisibility visibility = ClubVisibility.public,
  ClubStanding standing = ClubStanding.none,
  ClubRole role = ClubRole.member,
  int admins = 2,
}) => Club(
  id: 'c',
  name: 'Club',
  sport: ClubSport.cycling,
  visibility: visibility,
  standing: standing,
  role: role,
  memberCount: 184,
  adminCount: admins,
);

Matcher failsWith(ClubFailureType type) =>
    isA<Err<Object?>>().having((e) => e.failure, 'failure', ClubFailure(type));

void main() {
  group('Permisos: todas las combinaciones de relación y acción', () {
    const all = ClubAction.values;
    const member = {
      ClubAction.viewContent,
      ClubAction.viewMembers,
      ClubAction.chat,
      ClubAction.participate,
      ClubAction.seeBenefits,
      ClubAction.invite,
      ClubAction.leave,
    };
    final cases = <String, (Club Function(ClubVisibility), Set<ClubAction>?)>{
      for (final st in [
        ClubStanding.none,
        ClubStanding.requested,
        ClubStanding.rejected,
      ])
        st.name: ((v) => club(visibility: v, standing: st), null),
      'miembro': (
        (v) => club(visibility: v, standing: ClubStanding.member),
        member,
      ),
      'administrador con otros': (
        (v) => club(
          visibility: v,
          standing: ClubStanding.member,
          role: ClubRole.admin,
        ),
        {...all}..remove(ClubAction.delete),
      ),
      'único administrador': (
        (v) => club(
          visibility: v,
          standing: ClubStanding.member,
          role: ClubRole.admin,
          admins: 1,
        ),
        {...all},
      ),
    };
    for (final MapEntry(key: name, value: (build, allowed)) in cases.entries) {
      for (final v in ClubVisibility.values) {
        test('$name · ${v.name}', () {
          final expected =
              allowed ??
              (v == ClubVisibility.public
                  ? {ClubAction.viewContent, ClubAction.viewMembers}
                  : const <ClubAction>{});
          expect({
            for (final a in all)
              if (ClubPermissions.can(build(v), a)) a,
          }, expected);
        });
      }
    }

    test('el rol de administrador no vale fuera del club', () {
      final c = club(role: ClubRole.admin);
      expect(ClubPermissions.can(c, ClubAction.edit), isFalse);
    });

    test('cambiar rol y expulsar dependen también de la otra persona', () {
      const me = PersonRef(id: 'yo', name: 'Laura');
      const ana = PersonRef(id: 'ana', name: 'Ana');
      const anaMember = ClubMember(person: ana);
      const anaAdmin = ClubMember(person: ana, role: ClubRole.admin);
      const meAdmin = ClubMember(person: me, role: ClubRole.admin);
      final admin = club(standing: ClubStanding.member, role: ClubRole.admin);
      final sole = club(
        standing: ClubStanding.member,
        role: ClubRole.admin,
        admins: 1,
      );
      final plain = club(standing: ClubStanding.member);

      expect(ClubPermissions.canChangeRole(admin, anaMember), isTrue);
      expect(ClubPermissions.canChangeRole(admin, anaAdmin), isTrue);
      expect(ClubPermissions.canChangeRole(admin, meAdmin), isTrue);
      expect(ClubPermissions.canChangeRole(sole, meAdmin), isFalse);
      expect(ClubPermissions.canChangeRole(sole, anaMember), isTrue);
      expect(ClubPermissions.canChangeRole(plain, anaMember), isFalse);

      expect(ClubPermissions.canRemove(admin, anaMember, myId: 'yo'), isTrue);
      expect(ClubPermissions.canRemove(admin, anaAdmin, myId: 'yo'), isFalse);
      expect(ClubPermissions.canRemove(admin, meAdmin, myId: 'yo'), isFalse);
      expect(ClubPermissions.canRemove(plain, anaMember, myId: 'yo'), isFalse);
    });
  });

  group('Validadores', () {
    final now = DateTime(2026, 12, 10, 9);

    test('nombre, descripción y lugar', () {
      expect(ClubValidators.name('  '), ClubFieldError.empty);
      expect(ClubValidators.name('ab'), ClubFieldError.tooShort);
      expect(ClubValidators.name('a' * 61), ClubFieldError.tooLong);
      expect(ClubValidators.name('Elsa Club'), isNull);
      expect(ClubValidators.description(''), ClubFieldError.empty);
      expect(ClubValidators.description('', optional: true), isNull);
      expect(ClubValidators.description('a' * 301), ClubFieldError.tooLong);
      expect(ClubValidators.place('a' * 81), ClubFieldError.tooLong);
      expect(ClubValidators.text('a' * 501), ClubFieldError.tooLong);
    });

    test('fecha del evento', () {
      ClubFieldError? at(String v) => ClubValidators.moment(v, now);
      expect(at(''), ClubFieldError.empty);
      expect(at('13/12/2026'), ClubFieldError.invalidDate);
      expect(at('31/02/2027, 06:00'), ClubFieldError.invalidDate);
      expect(at('13/12/2026, 25:00'), ClubFieldError.invalidDate);
      expect(at('10/12/2026, 08:59'), ClubFieldError.pastDate);
      expect(at('10/12/2026, 09:01'), isNull);
      expect(
        ClubValidators.parseMoment('13/12/2026, 06:05'),
        DateTime(2026, 12, 13, 6, 5),
      );
    });

    test('inicio y fin del reto', () {
      ClubFieldError? r(String v) => ClubValidators.range(v, now);
      expect(r('01/01/2027 a'), ClubFieldError.invalidDate);
      expect(r('31/12/2027 a 01/01/2027'), ClubFieldError.endBeforeStart);
      expect(r('01/11/2026 a 09/12/2026'), ClubFieldError.pastDate);
      expect(r('01/11/2026 a 10/12/2026'), isNull);
    });

    test('meta', () {
      expect(ClubValidators.goal(''), ClubFieldError.empty);
      expect(ClubValidators.goal('km'), ClubFieldError.invalidNumber);
      expect(ClubValidators.goal('0'), ClubFieldError.invalidNumber);
      expect(ClubValidators.goal('5.000 km'), isNull);
      expect(ClubValidators.parseGoal('5.000 km'), 5000);
    });

    test('la máscara pone los separadores y deja borrar', () {
      String type(ElsaDigitsMask mask, String v) => mask
          .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: v))
          .text;
      expect(type(ElsaDigitsMask.moment, '131220260605'), '13/12/2026, 06:05');
      expect(type(ElsaDigitsMask.moment, '13/'), '13');
      expect(
        type(ElsaDigitsMask.dateRange, '01012027311220279'),
        '01/01/2027 a 31/12/2027',
      );
    });
  });

  group('Entidades y textos', () {
    test('entrar y salir ajustan relación, rol y conteo', () {
      final joined = club().joined();
      expect(joined.isMember, isTrue);
      expect(joined.memberCount, 185);
      final asked = club(visibility: ClubVisibility.private).joined();
      expect(asked.standing, ClubStanding.requested);
      expect(asked.memberCount, 184);
      final left = club(
        standing: ClubStanding.member,
        role: ClubRole.admin,
      ).left();
      expect(left.standing, ClubStanding.none);
      expect(left.memberCount, 183);
      expect(left.adminCount, 1);
    });

    test('reto: días, avance del tiempo y fin', () {
      final c = ClubChallenge(
        id: 'h',
        clubId: 'c',
        metric: ClubChallengeMetric.distance,
        groupGoal: 5000,
        start: DateTime(2026, 12),
        end: DateTime(2026, 12, 31),
      );
      expect(c.daysLeft(DateTime(2026, 12, 10, 23)), 21);
      expect(c.elapsed(DateTime(2026, 12, 16)), closeTo(.5, .01));
      expect(c.isOver(DateTime(2026, 12, 31, 23)), isFalse);
      expect(c.isOver(DateTime(2027)), isTrue);
      expect(c.daysLeft(DateTime(2027, 2)), 0);
      expect(challengeName(s, c), 'Rodar 5.000 km');
    });

    test('destacados: fijos primero y, entre ellos, el más reciente', () {
      ClubHighlight h(String id, int day, {bool pinned = false}) =>
          ClubHighlight(
            id: id,
            clubId: 'c',
            kind: ClubHighlightKind.text,
            text: '',
            createdAt: DateTime(2026, 1, day),
            pinned: pinned,
          );
      final list = [
        h('a', 9),
        h('b', 1, pinned: true),
        h('c', 5, pinned: true),
        h('d', 10),
      ]..sort(ClubHighlight.compare);
      expect([for (final x in list) x.id], ['c', 'b', 'd', 'a']);
    });

    test('textos con datos', () {
      expect(s.clubMembers(1), '1 miembro');
      expect(s.clubMembers(1840), '1.840 miembros');
      expect(
        s.clubEventRow(DateTime(2026, 12, 13, 6), 'Parque Simón, Bogotá'),
        'dom 13 dic · Parque Simón',
      );
      expect(
        s.clubEventMoment(DateTime(2026, 12, 13, 18, 5)),
        'dom 13 dic, 6:05 p. m.',
      );
      expect(
        s.clubParticipationRow(3, 1),
        '3 eventos · 1 beneficio disponible',
      );
      expect(
        clubHeaderDetail(
          s,
          club(standing: ClubStanding.member, role: ClubRole.admin),
        ),
        'Público · 184 miembros · Administrador',
      );
      expect(
        clubHeaderDetail(s, club(visibility: ClubVisibility.private)),
        s.clubPrivate,
      );
    });

    test('el modelo va y vuelve por JSON en snake_case', () {
      const m = ClubModel(
        id: 'c',
        name: 'Elsa Club',
        memberCount: 3,
        standing: ClubStanding.member,
        role: ClubRole.admin,
      );
      expect(m.toJson(), containsPair('member_count', 3));
      expect(ClubModel.fromJson(m.toJson()).toEntity().isAdmin, isTrue);
    });
  });

  group('Casos de uso', () {
    late ClubsWorld w;
    setUp(() => w = ClubsWorld());

    test('unirse: el plan Free llega a 5 y Premium no tiene límite', () async {
      expect((await w.repository.countMemberships()).ok, 4);
      expect(await w.join(await w.club(ClubsFake.uciId)), isA<Ok<void>>());
      final trail = await w.club(ClubsFake.trailId);
      expect(await w.join(trail), failsWith(ClubFailureType.planLimit));
      expect((await w.club(ClubsFake.trailId)).standing, ClubStanding.none);
      await StartPremium(w.goals)(const NoParams());
      expect(await w.join(trail), isA<Ok<void>>());
    });

    test('el único administrador no sale ni deja el rol', () async {
      final c = await w.club(ClubsFake.caleraId);
      expect(c.isSoleAdmin, isTrue);
      expect(
        await LeaveClub(w.repository)(c),
        failsWith(ClubFailureType.soleAdmin),
      );
      final me = (await w.repository.getMembers(c.id)).ok.items.first;
      expect(
        await ChangeMemberRole(w.repository)(
          MemberRoleParams(c, me, ClubRole.member),
        ),
        failsWith(ClubFailureType.soleAdmin),
      );
    });

    test('sin permiso no sale nada al servidor', () async {
      final c = await w.club(ClubsFake.elsaId);
      w.changes.clear();
      const ana = ClubMember(
        person: PersonRef(id: 'm-1', name: 'Ana'),
      );
      const no = ClubFailureType.forbidden;
      expect(await DeleteClub(w.repository)(c), failsWith(no));
      expect(
        await RemoveClubMember(w.repository)(MemberParams(c, ana)),
        failsWith(no),
      );
      expect(
        await UpdateClub(w.repository)(UpdateClubParams(c, ClubDraft.of(c))),
        failsWith(no),
      );
      expect(w.changes, isEmpty);
    });

    test('crear: valida, recorta y no repite nombre', () async {
      final create = CreateClub(w.repository);
      const d = ClubDraft(
        name: '  Mi Grupeta ',
        description: 'Rodamos',
        city: 'Cali',
      );
      expect(
        await create(const ClubDraft(name: 'a')),
        failsWith(ClubFailureType.invalid),
      );
      final c = (await create(d)).ok;
      expect(c.name, 'Mi Grupeta');
      expect(c.isSoleAdmin, isTrue);
      expect(c.memberCount, 1);
      expect(
        await create(d.copyWith(name: 'elsa club')),
        failsWith(ClubFailureType.nameTaken),
      );
    });
  });

  group('Repositorio', () {
    late ClubsWorld w;
    setUp(() => w = ClubsWorld());

    test('unirse se publica al instante y se revierte si falla', () async {
      await w.club(ClubsFake.joinFailsId);
      w.changes.clear();
      final r = await w.repository.join(ClubsFake.joinFailsId);
      expect(r, failsWith(ClubFailureType.saveFailed));
      await Future<void>.delayed(Duration.zero);
      final states = [for (final c in w.changes) (c as ClubUpdated).club];
      expect([for (final c in states) c.isMember], [true, false]);
      expect([for (final c in states) c.memberCount], [59, 58]);
    });

    test('aceptar una solicitud suma a la persona a los miembros', () async {
      await w.club(ClubsFake.caleraId);
      final ask = (await w.repository.getRequests(ClubsFake.caleraId)).ok;
      expect(ask, hasLength(2));
      await w.repository.answerRequest(
        ClubsFake.caleraId,
        ask.first,
        accept: true,
      );
      final c = await w.club(ClubsFake.caleraId);
      expect(c.memberCount, 13);
      expect(c.pendingRequests, 1);
      final found = await w.repository.getMembers(
        ClubsFake.caleraId,
        text: 'carlos mejia',
      );
      expect(
        found.ok.items.map((m) => m.person.id),
        contains(ask.first.person.id),
      );
    });

    test('traduce los errores del servidor', () async {
      expect(
        await w.repository.getClub(ClubsFake.goneId),
        failsWith(ClubFailureType.notFound),
      );
      expect(
        await w.repository.getEvents(ClubsFake.trailId),
        failsWith(ClubFailureType.forbidden),
      );
      w.remote.offline = true;
      expect(
        await w.repository.getMyClubs(),
        failsWith(ClubFailureType.offline),
      );
      expect(
        () => w.remote.fetchMine(),
        throwsA(
          isA<ClubsException>().having(
            (e) => e.code,
            'code',
            ClubsException.offline,
          ),
        ),
      );
    });

    test('sin sesión no pide nada; elegir logo no está disponible', () async {
      expect(
        await w.repository.pickLogo(),
        failsWith(ClubFailureType.mediaUnavailable),
      );
      w.viewer = null;
      expect(
        await w.repository.getMyClubs(),
        failsWith(ClubFailureType.notLoaded),
      );
    });

    test('la lista de miembros cuenta a todos y pagina sin repetir', () async {
      final ids = <String>{};
      String? cursor;
      var n = 0;
      do {
        final p = (await w.repository.getMembers(
          ClubsFake.elsaId,
          cursor: cursor,
        )).ok;
        ids.addAll(p.items.map((m) => m.person.id));
        n += p.items.length;
        cursor = p.nextCursor;
      } while (cursor != null);
      expect(n, 184);
      expect(ids, hasLength(184));
    });
  });
}
