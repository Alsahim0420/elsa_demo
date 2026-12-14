import 'package:app_elsa_360/core/domain/person_ref.dart';
import 'package:app_elsa_360/core/di/injection_container.dart';
import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_session.dart';
import 'package:app_elsa_360/features/auth/domain/entities/social_provider.dart';
import 'package:app_elsa_360/features/auth/domain/repositories/auth_repository.dart';
import 'package:app_elsa_360/features/auth/domain/usecases/deactivate_account.dart';
import 'package:app_elsa_360/features/auth/domain/usecases/delete_account.dart';
import 'package:app_elsa_360/features/auth/domain/usecases/sign_in_with_provider.dart';
import 'package:app_elsa_360/features/auth/domain/usecases/sign_out.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/fake_integrations_remote_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/health_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/datasources/provider_auth_data_source.dart';
import 'package:app_elsa_360/features/integrations/data/repositories/integrations_repository_impl.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_connection.dart';
import 'package:app_elsa_360/features/integrations/domain/entities/integration_provider.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/get_connections.dart';
import 'package:app_elsa_360/features/integrations/domain/usecases/watch_connections.dart';
import 'package:app_elsa_360/features/profile/data/datasources/fake_profile_remote_data_source.dart';
import 'package:app_elsa_360/features/profile/data/datasources/profile_exception.dart';
import 'package:app_elsa_360/features/profile/data/datasources/profile_photo_source.dart';
import 'package:app_elsa_360/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile.dart';
import 'package:app_elsa_360/features/profile/domain/entities/profile_summary.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/change_profile_photo.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/get_profile.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/get_profile_summary.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/reset_zones.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/save_zones.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/update_availability.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/update_body_metrics.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/update_personal_data.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/update_preferences.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/update_privacy.dart';
import 'package:app_elsa_360/features/profile/domain/usecases/watch_profile.dart';
import 'package:app_elsa_360/features/profile/domain/validators/profile_validators.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/account/account_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/availability/availability_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/nutrition/nutrition_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/personal_data/personal_data_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/preferences/preferences_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/privacy/privacy_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/profile/profile_bloc.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/profile_form_status.dart';
import 'package:app_elsa_360/features/profile/presentation/bloc/zones/zones_bloc.dart';
import 'package:app_elsa_360/features/social/data/datasources/fake_social_remote_data_source.dart';
import 'package:app_elsa_360/features/social/data/datasources/post_photo_source.dart';
import 'package:app_elsa_360/features/social/data/repositories/social_repository_impl.dart';
import 'package:app_elsa_360/features/social/domain/usecases/get_my_social_counts.dart';
import 'package:app_elsa_360/features/social/domain/usecases/watch_social.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/challenges_local_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/datasources/fake_challenges_remote_data_source.dart';
import 'package:app_elsa_360/features/challenges/data/repositories/challenges_repository_impl.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/get_my_challenges.dart';
import 'package:app_elsa_360/features/challenges/domain/usecases/watch_challenges.dart';
import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';
import '../goals/goals_test_helpers.dart' show testNow, until;

/// Repositorio real con fuentes simuladas sin latencia; hoy es [testNow].
class ProfileWorld {
  ProfileWorld({bool noActivities = false, this.stravaOff = false})
    : remote = FakeProfileRemoteDataSource(
        latency: Duration.zero,
        noActivities: noActivities,
        now: () => testNow,
      );

  final FakeProfileRemoteDataSource remote;
  final bool stravaOff;
  final photos = FakeProfilePhotoSource(latency: Duration.zero);
  late final repository = ProfileRepositoryImpl(remote: remote, photos: photos);
  late final integrations = IntegrationsRepositoryImpl(
    remote: FakeIntegrationsRemoteDataSource(
      latency: Duration.zero,
      initial: stravaOff
          ? FakeIntegrationsRemoteDataSource.allDisconnected
          : null,
      now: () => testNow,
    ),
    auth: FakeProviderAuthDataSource(latency: Duration.zero),
    health: FakeHealthDataSource(latency: Duration.zero),
    now: () => testNow,
  );

  late final social = SocialRepositoryImpl(
    remote: FakeSocialRemoteDataSource(latency: Duration.zero),
    photos: const UnavailablePostPhotoSource(),
    viewer: () => PersonRef(id: current.userId, name: 'Laura Gómez'),
  );

  late final challengesRemote = FakeChallengesRemoteDataSource(
    latency: Duration.zero,
    pageSize: 3,
    now: () => testNow,
  );
  late final challenges = ChallengesRepositoryImpl(
    remote: challengesRemote,
    local: InMemoryChallengesLocalDataSource(),
    viewer: () => PersonRef(id: current.userId, name: 'Laura Gómez'),
    now: () => testNow,
  );

  Future<Profile> signIn([String userId = 'u-laura']) async =>
      (await repository.load(userId, name: 'Laura Gómez') as Ok<Profile>).value;

  Profile get current => repository.current!;

  ProfileBloc profileBloc() => ProfileBloc(
    getProfile: GetProfile(repository),
    getSummary: GetProfileSummary(repository),
    getConnections: GetConnections(integrations),
    watchProfile: WatchProfile(repository),
    watchConnections: WatchConnections(integrations),
    getCounts: GetMySocialCounts(social),
    watchSocial: WatchSocial(social),
    getChallenges: GetMyChallenges(challenges),
    watchChallenges: WatchChallenges(challenges),
    now: () => testNow,
  );

  PersonalDataBloc personal() => PersonalDataBloc(
    getProfile: GetProfile(repository),
    update: UpdatePersonalData(repository),
    changePhoto: ChangeProfilePhoto(repository),
    now: () => testNow,
  );

  NutritionBloc nutrition() => NutritionBloc(
    getProfile: GetProfile(repository),
    update: UpdateBodyMetrics(repository),
  );

  AvailabilityBloc availability() => AvailabilityBloc(
    getProfile: GetProfile(repository),
    update: UpdateAvailability(repository),
  );

  PreferencesBloc preferences() => PreferencesBloc(
    getProfile: GetProfile(repository),
    update: UpdatePreferences(repository),
  );

  PrivacyBloc privacy() => PrivacyBloc(
    getProfile: GetProfile(repository),
    update: UpdatePrivacy(repository, now: () => testNow),
    now: () => testNow,
  );

  ZonesBloc zones({DateTime? now}) => ZonesBloc(
    getProfile: GetProfile(repository),
    saveZones: SaveZones(repository, now: () => testNow),
    resetZones: ResetZones(repository, now: () => testNow),
    now: () => now ?? testNow,
  );
}

bool _ready(ProfileFormStatus s) => s == ProfileFormStatus.ready;

void main() {
  late ProfileWorld world;

  setUp(() => world = ProfileWorld());

  group('ProfileBloc (Mi Perfil)', () {
    test('carga perfil, resumen de 30 días y Strava conectado', () async {
      await world.signIn();
      final bloc = world.profileBloc();
      addTearDown(bloc.close);
      final ready = until(
        bloc.stream,
        (s) => s.summaryStatus == ProfileStatus.ready,
      );
      bloc.add(const ProfileStarted());
      final s = await ready;
      expect(s.profile?.personal.fullName, 'Laura Gómez');
      expect(s.summary?.stats.distanceKm, 412);
      expect(s.summary?.streakDays, 12);
      expect(s.stravaLinked, isTrue);
      expect(s.hasNoActivities, isFalse);
    });

    test('cambiar periodo y deporte vuelve a pedir el resumen', () async {
      await world.signIn();
      final bloc = world.profileBloc();
      addTearDown(bloc.close);
      final first = until(
        bloc.stream,
        (s) => s.summaryStatus == ProfileStatus.ready,
      );
      bloc.add(const ProfileStarted());
      final days30 = (await first).summary!.stats.distanceKm;

      final total = until(
        bloc.stream,
        (s) =>
            s.period == StatsPeriod.total &&
            s.sport == StatsSport.cycling &&
            s.summaryStatus == ProfileStatus.ready,
      );
      bloc
        ..add(const ProfilePeriodChanged(StatsPeriod.total))
        ..add(const ProfileSportChanged(StatsSport.cycling));
      final s = await total;
      expect(s.summary!.stats.distanceKm, isNot(days30));
    });

    test('«Retos» sale de mis retos y cambia al unirme y salir', () async {
      await world.signIn();
      final bloc = world.profileBloc();
      addTearDown(bloc.close);
      final ready = until(bloc.stream, (s) => s.challenges != null);
      bloc.add(const ProfileStarted());
      final s = await ready;
      // En curso 4, y terminados o cerrados hace 4, 10 y 12 días.
      int? count(StatsPeriod p, [StatsSport sport = StatsSport.all]) =>
          s.copyWith(period: p, sport: sport).challengeCount(testNow);
      expect(count(StatsPeriod.days7), 5);
      expect(count(StatsPeriod.days30), 7);
      expect(count(StatsPeriod.total), 7);
      expect(count(StatsPeriod.total, StatsSport.running), 0);

      const id = FakeChallengesRemoteDataSource.quickId;
      await world.challenges.getChallenge(id);
      var wait = until(bloc.stream, (s) => s.challengeCount(testNow) == 8);
      await world.challenges.join(id);
      await wait;
      wait = until(bloc.stream, (s) => s.challengeCount(testNow) == 7);
      await world.challenges.leave(id);
      await wait;
    });

    test('si los retos fallan, lo demás del perfil se ve igual', () async {
      await world.signIn();
      world.challengesRemote.failLoads = true;
      final bloc = world.profileBloc();
      addTearDown(bloc.close);
      final ready = until(
        bloc.stream,
        (s) => s.summaryStatus == ProfileStatus.ready,
      );
      bloc.add(const ProfileStarted());
      await ready;
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.challengeCount(testNow), isNull);
      expect(bloc.state.status, ProfileStatus.ready);
    });

    test('sin actividades y error con «Reintentar»', () async {
      world = ProfileWorld(noActivities: true);
      await world.signIn();
      world.remote.failLoads = true;
      world.repository.clear();
      final bloc = world.profileBloc();
      addTearDown(bloc.close);
      final failed = until(
        bloc.stream,
        (s) => s.status == ProfileStatus.failure,
      );
      bloc.add(const ProfileStarted());
      await failed;

      world.remote.failLoads = false;
      await world.signIn();
      final ready = until(
        bloc.stream,
        (s) => s.summaryStatus == ProfileStatus.ready,
      );
      bloc.add(const ProfileRetried());
      expect((await ready).hasNoActivities, isTrue);
    });

    test('se entera de los cambios del perfil sin recargar', () async {
      await world.signIn();
      final bloc = world.profileBloc();
      addTearDown(bloc.close);
      final ready = until(bloc.stream, (s) => s.profile != null);
      bloc.add(const ProfileStarted());
      await ready;

      final renamed = until(
        bloc.stream,
        (s) => s.profile?.personal.fullName == 'Laura G. Pérez',
      );
      await world.repository.save(
        world.current.copyWith(
          personal: world.current.personal.copyWith(fullName: 'Laura G. Pérez'),
        ),
      );
      await renamed;
    });
  });

  group('PersonalDataBloc', () {
    test('carga, valida al guardar y guarda en el perfil', () async {
      await world.signIn();
      final bloc = world.personal();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const PersonalDataStarted());
      final s = await loaded;
      expect(s.form.fullName, 'Laura Gómez');
      expect(s.form.birthDate, '14/03/1990');
      expect(s.isDirty, isFalse);

      // Teléfono mal escrito: no guarda y muestra el error.
      bloc.add(PersonalDataEdited(s.form.copyWith(phone: '123')));
      final shown = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const PersonalDataSubmitted());
      final invalid = await shown;
      expect(invalid.phoneError, ProfileError.phoneInvalid);
      expect(invalid.isDirty, isTrue);
      expect(world.remote.saves, 0);

      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc
        ..add(
          PersonalDataEdited(
            invalid.form.copyWith(
              phone: '310 555 0101',
              level: SportLevel.advanced,
            ),
          ),
        )
        ..add(const PersonalDataSubmitted());
      final done = await saved;
      expect(done.outcome, ProfileSaveOutcome.planMayChange);
      expect(done.isDirty, isFalse);
      expect(world.current.personal.phone, '310 555 0101');
      expect(world.current.personal.level, SportLevel.advanced);
      // Lo que no está en el formulario se conserva.
      expect(world.current.personal.bloodType, BloodType.oPositive);
    });

    test('error al guardar: sigue editando y avisa', () async {
      await world.signIn();
      final bloc = world.personal();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const PersonalDataStarted());
      final s = await loaded;
      world.remote.failSaves = true;
      final failed = until(bloc.stream, (s) => s.saveFailedId == 1);
      bloc
        ..add(PersonalDataEdited(s.form.copyWith(city: 'Envigado')))
        ..add(const PersonalDataSubmitted());
      final f = await failed;
      expect(f.status, ProfileFormStatus.ready);
      expect(f.isDirty, isTrue);
      expect(world.current.personal.city, 'Medellín');
    });

    test('foto: «Muy pronto», formato no soportado y subida', () async {
      await world.signIn();
      final bloc = world.personal();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const PersonalDataStarted());
      await loaded;

      final soon = until(bloc.stream, (s) => s.photoSoonId == 1);
      bloc.add(const PersonalDataPhotoRequested());
      expect((await soon).photoStatus, PhotoStatus.idle);

      world.photos.next = ProfileException.photoUnsupported;
      final uploading = until(
        bloc.stream,
        (s) => s.photoStatus == PhotoStatus.uploading,
      );
      final unsupported = until(
        bloc.stream,
        (s) => s.photoStatus == PhotoStatus.unsupported,
      );
      bloc.add(const PersonalDataPhotoRequested());
      await uploading;
      await unsupported;

      world.photos.next = 'https://fotos.elsa.co/laura.jpg';
      final uploaded = until(bloc.stream, (s) => s.photoUrl != null);
      bloc.add(const PersonalDataPhotoRequested());
      expect((await uploaded).photoStatus, PhotoStatus.idle);
      expect(world.current.photoUrl, 'https://fotos.elsa.co/laura.jpg');
    });
  });

  group('NutritionBloc', () {
    test('peso en vivo, validación y guardado (avisa del plan)', () async {
      await world.signIn();
      final bloc = world.nutrition();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const NutritionStarted());
      final s = await loaded;
      expect(s.form.weight, '62');
      expect(s.form.toTarget, 2);

      final shown = until(bloc.stream, (s) => s.showErrors);
      bloc
        ..add(NutritionEdited(s.form.copyWith(weight: '20')))
        ..add(const NutritionSubmitted());
      expect((await shown).weightError, ProfileError.weightRange);

      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc
        ..add(NutritionEdited(s.form.copyWith(weight: '68,5')))
        ..add(const NutritionSubmitted());
      expect((await saved).outcome, ProfileSaveOutcome.planMayChange);
      expect(world.current.body.weightKg, 68.5);
      expect(world.current.basic.weightKg, 68.5);
    });
  });

  group('AvailabilityBloc', () {
    test('franjas, máximo de 24 horas y guardado', () async {
      await world.signIn();
      final bloc = world.availability();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const AvailabilityStarted());
      final s = await loaded;
      expect(s.days, hasLength(7));

      final shown = until(bloc.stream, (s) => s.showErrors);
      bloc
        ..add(const AvailabilityHoursChanged(6, '25'))
        ..add(const AvailabilitySubmitted());
      expect((await shown).hoursError(6), ProfileError.hoursMax);

      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc
        ..add(const AvailabilityHoursChanged(6, '2,5'))
        ..add(const AvailabilitySlotToggled(6, DaySlot.night))
        ..add(const AvailabilitySubmitted());
      await saved;
      final sunday = world.current.availability.days[6];
      expect(sunday.maxHours, 2.5);
      expect(sunday.slots, contains(DaySlot.night));
    });

    test('un día en blanco muestra el aviso', () async {
      await world.signIn();
      final bloc = world.availability();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const AvailabilityStarted());
      final s = await loaded;
      final day = s.days.indexWhere((d) => d.slots.isNotEmpty);
      final blank = until(bloc.stream, (s) => s.hasBlankDays);
      for (final slot in s.days[day].slots) {
        bloc.add(AvailabilitySlotToggled(day, slot));
      }
      bloc.add(const AvailabilityHoursChanged(0, ''));
      if (day != 0) bloc.add(AvailabilityHoursChanged(day, ''));
      expect((await blank).isDirty, isTrue);
    });
  });

  group('PreferencesBloc y PrivacyBloc', () {
    test('cambiar a millas se guarda en el perfil', () async {
      await world.signIn();
      final bloc = world.preferences();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const PreferencesStarted());
      await loaded;
      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc
        ..add(const PreferencesUnitChanged(DistanceUnit.miles))
        ..add(const PreferencesSubmitted());
      await saved;
      expect(world.current.preferences.distanceUnit, DistanceUnit.miles);
    });

    test('menor de edad: perfil solo para seguidores y bloqueado', () async {
      final p = await world.signIn();
      await world.repository.save(
        p.copyWith(
          personal: p.personal.copyWith(birthDate: DateTime(2009, 12, 11)),
        ),
      );
      final bloc = world.privacy();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const PrivacyStarted());
      final s = await loaded;
      expect(s.isMinor, isTrue);
      expect(s.form.profile, ProfileVisibility.followers);

      bloc.add(const PrivacyProfileChanged(ProfileVisibility.public));
      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc
        ..add(const PrivacyActivitiesChanged(ActivityVisibility.onlyMe))
        ..add(const PrivacySubmitted());
      final done = await saved;
      expect(done.form.profile, ProfileVisibility.followers);
      expect(world.current.privacy.profile, ProfileVisibility.followers);
      expect(world.current.privacy.activities, ActivityVisibility.onlyMe);
    });
  });

  group('ZonesBloc', () {
    Future<ZonesBloc> started() async {
      await world.signIn();
      final bloc = world.zones();
      addTearDown(bloc.close);
      final loaded = until(bloc.stream, (s) => _ready(s.status));
      bloc.add(const ZonesStarted());
      await loaded;
      return bloc;
    }

    test('estimadas de PER-012; carrera y natación sin zonas', () async {
      final bloc = await started();
      expect(bloc.state.set?.threshold, 240);
      expect(bloc.state.set?.source, ZoneSource.estimated);
      expect(bloc.state.zones, hasLength(6));
      final running = until(
        bloc.stream,
        (s) => s.sport == ProfileSport.running,
      );
      bloc.add(const ZonesSportChanged(ProfileSport.running));
      expect((await running).hasSport, isFalse);
    });

    test('editar el umbral recalcula y guardar las deja «Propias»', () async {
      final bloc = await started();
      final recalculated = until(bloc.stream, (s) => s.thresholdText == '250');
      bloc
        ..add(const ZonesEditStarted())
        ..add(const ZonesThresholdChanged('250'));
      final s = await recalculated;
      expect(s.isDirty, isTrue);
      expect(
        [for (final z in s.zones.take(5)) z.to],
        [137, 187, 225, 262, 300],
      );

      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc.add(const ZonesSubmitted());
      await saved;
      final set = world.current.zones.of(
        ProfileSport.cycling,
        ZoneMetric.power,
      )!;
      expect(set.threshold, 250);
      expect(set.source, ZoneSource.custom);
      expect(set.updatedAt, testNow);
    });

    test(
      'ajustar una zona: la siguiente se corre; si se cruza, error',
      () async {
        final bloc = await started();
        final moved = until(
          bloc.stream,
          (s) => s.endTexts.isNotEmpty && s.endTexts[1] == '190',
        );
        bloc
          ..add(const ZonesEditStarted())
          ..add(const ZonesEndChanged(1, '190'));
        final s = await moved;
        expect(s.zones[2].from, 191);
        expect(s.isValid, isTrue);

        final crossed = until(bloc.stream, (s) => s.showErrors);
        bloc
          ..add(const ZonesEndChanged(1, '230'))
          ..add(const ZonesSubmitted());
        final bad = await crossed;
        expect(bad.zonesError, isNotNull);
        expect(bad.endError(1), isNotNull);

        final empty = until(bloc.stream, (s) => s.endTexts[0].isEmpty);
        bloc.add(const ZonesEndChanged(0, ''));
        expect((await empty).endError(0), ProfileError.required);
      },
    );

    test('restablecer vuelve a las estimadas', () async {
      final bloc = await started();
      final saved = until(
        bloc.stream,
        (s) => s.status == ProfileFormStatus.saved,
      );
      bloc
        ..add(const ZonesEditStarted())
        ..add(const ZonesThresholdChanged('260'))
        ..add(const ZonesSubmitted());
      await saved;

      final reset = until(bloc.stream, (s) => s.resetId == 1);
      bloc.add(const ZonesResetConfirmed());
      final s = await reset;
      expect(s.set?.source, ZoneSource.estimated);
      expect(s.set?.threshold, 240);
      expect(
        world.current.zones
            .of(ProfileSport.cycling, ZoneMetric.power)
            ?.threshold,
        240,
      );
    });

    test('propias de hace más de 90 días: «Revisa tus zonas»', () async {
      await world.signIn();
      final saved = await SaveZones(world.repository, now: () => testNow)(
        const SaveZonesParams(
          sport: ProfileSport.cycling,
          metric: ZoneMetric.power,
          threshold: 250,
        ),
      );
      expect(saved, isA<Ok<ZoneSet>>());
      final later = world.zones(now: testNow.add(const Duration(days: 91)));
      addTearDown(later.close);
      final loaded = until(later.stream, (s) => _ready(s.status));
      later.add(const ZonesStarted());
      expect((await loaded).needsReview, isTrue);
    });
  });

  group('AccountBloc (pasa por auth)', () {
    Future<(AccountBloc, AuthRepository)> signedIn() async {
      await initTestDependencies();
      final auth = sl<AuthRepository>();
      await sl<SignInWithProvider>()(SocialProvider.google);
      expect(auth.currentSession.status, isNot(AuthStatus.unauthenticated));
      final bloc = AccountBloc(
        signOut: sl<SignOut>(),
        deactivate: sl<DeactivateAccount>(),
        delete: sl<DeleteAccount>(),
      );
      addTearDown(bloc.close);
      return (bloc, auth);
    }

    test('desactivar deja la sesión desactivada (reactivable)', () async {
      final (bloc, auth) = await signedIn();
      final deactivated = until(
        auth.sessionChanges,
        (s) => s.status == AuthStatus.deactivated,
      );
      bloc.add(const AccountDeactivateRequested());
      final session = await deactivated;
      expect(session.reactivableUntil, isNotNull);
    });

    test('eliminar y cerrar sesión dejan la sesión cerrada', () async {
      final (bloc, auth) = await signedIn();
      final out = until(
        auth.sessionChanges,
        (s) => s.status == AuthStatus.unauthenticated,
      );
      bloc.add(const AccountDeleteRequested());
      await out;

      final (bloc2, auth2) = await signedIn();
      final out2 = until(
        auth2.sessionChanges,
        (s) => s.status == AuthStatus.unauthenticated,
      );
      bloc2.add(const AccountSignOutRequested());
      await out2;
    });
  });

  test('«Sin Strava»: Mi Perfil ofrece conectarlo', () async {
    world = ProfileWorld(stravaOff: true);
    await world.signIn();
    final bloc = world.profileBloc();
    addTearDown(bloc.close);
    final ready = until(bloc.stream, (s) => s.strava != null);
    bloc.add(const ProfileStarted());
    final s = await ready;
    expect(s.strava?.provider, IntegrationProvider.strava);
    expect(s.strava?.status, IntegrationStatus.disconnected);
    expect(s.stravaLinked, isFalse);
  });
}
