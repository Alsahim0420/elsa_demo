import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/core/l10n/app_strings.dart';
import 'package:app_elsa_360/core/usecase/usecase.dart';
import 'package:app_elsa_360/features/live_tracking/data/datasources/live_tracking_remote_data_source.dart';
import 'package:app_elsa_360/features/live_tracking/data/datasources/location_data_source.dart';
import 'package:app_elsa_360/features/live_tracking/data/models/tracking_models.dart';
import 'package:app_elsa_360/features/live_tracking/data/repositories/tracking_repository_impl.dart';
import 'package:app_elsa_360/features/live_tracking/domain/entities/live_tracking.dart';
import 'package:app_elsa_360/features/live_tracking/domain/entities/tracking_failure.dart';
import 'package:app_elsa_360/features/live_tracking/domain/usecases/tracking_usecases.dart';
import 'package:app_elsa_360/features/live_tracking/domain/validators/tracking_validators.dart';
import 'package:app_elsa_360/features/live_tracking/presentation/bloc/tracking/tracking_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../goals/goals_test_helpers.dart' show testNow, until;

const s = AppStringsEs();

/// Repositorio real con fuentes simuladas sin latencia.
class TrackingWorld {
  TrackingWorld({
    bool activeElsewhere = false,
    Set<String>? failingPhones,
    bool granted = true,
    bool grantOnSettings = true,
    bool failLoads = false,
  }) : remote = FakeLiveTrackingRemoteDataSource(
         latency: Duration.zero,
         activeElsewhere: activeElsewhere,
         failingPhones: failingPhones,
         failLoads: failLoads,
         now: () => testNow,
       ),
       location = FakeLocationDataSource(
         granted: granted,
         grantOnSettings: grantOnSettings,
       );

  final FakeLiveTrackingRemoteDataSource remote;
  final FakeLocationDataSource location;
  late final repository = TrackingRepositoryImpl(
    remote: remote,
    location: location,
  );
  late final load = LoadTrackingSetup(repository);
  late final start = StartTracking(repository);
  late final stop = StopTracking(repository);
  late final openSettings = OpenLocationSettings(repository);

  TrackingBloc bloc() => TrackingBloc(
    loadSetup: load,
    startTracking: start,
    stopTracking: stop,
    openSettings: openSettings,
  );
}

TrackingFailureType? failure(Result<Object?> r) => switch (r) {
  Err(failure: TrackingFailure(:final type)) => type,
  _ => null,
};

void main() {
  const marta = TrackingContact(
    id: 'c1',
    name: 'Marta Gómez',
    phone: '3001234567',
  );

  group('validadores', () {
    test('otro número: opcional, 10 dígitos que empiezan por 3', () {
      expect(TrackingValidators.otherPhone(''), isNull);
      expect(TrackingValidators.otherPhone('310 555 0142'), isNull);
      expect(TrackingValidators.otherPhone('3105550142'), isNull);
      expect(
        TrackingValidators.otherPhone('210 555 0142'),
        TrackingFieldError.phoneInvalid,
      );
      expect(
        TrackingValidators.otherPhone('310 555 014'),
        TrackingFieldError.phoneInvalid,
      );
      expect(
        TrackingValidators.otherPhone('310-555-0142'),
        TrackingFieldError.phoneInvalid,
      );
    });

    test('al menos un destinatario', () {
      expect(
        TrackingValidators.recipients(contacts: 0, otherPhone: ' '),
        TrackingFieldError.noRecipient,
      );
      expect(
        TrackingValidators.recipients(contacts: 1, otherPhone: ''),
        isNull,
      );
      expect(
        TrackingValidators.recipients(contacts: 0, otherPhone: '310'),
        isNull,
      );
    });

    test('formato y textos', () {
      expect(TrackingValidators.format('3105550101'), '310 555 0101');
      expect(
        s.trackingConsent(['Marta Gómez'], ['310 555 0101']),
        'Se envía a Marta Gómez y al 310 555 0101 hasta que termines o 10 '
        'horas.',
      );
      expect(
        s.trackingConsent(['Marta Gómez'], []),
        'Se envía a Marta Gómez hasta que termines o 10 horas.',
      );
      expect(s.trackingHeightValue(1.74), '1,74 m');
    });
  });

  group('casos de uso', () {
    test('cargar: contacto del perfil y sin seguimiento activo', () async {
      final w = TrackingWorld();
      final r = (await w.load(const NoParams())) as Ok<TrackingSetup>;
      expect(r.value.contacts.single.name, 'Marta Gómez');
      expect(r.value.active, isNull);
      final failed = TrackingWorld(failLoads: true);
      expect(
        failure(await failed.load(const NoParams())),
        TrackingFailureType.loadFailed,
      );
    });

    test('empezar: dura 10 horas y marca los números sin WhatsApp', () async {
      final w = TrackingWorld(failingPhones: {'3105550101'});
      final r = await w.start(
        const StartTrackingParams(
          contacts: [marta],
          otherPhone: '310 555 0101',
        ),
      );
      final t = (r as Ok<LiveTracking>).value;
      expect(t.endsAt, testNow.add(const Duration(hours: 10)));
      expect(t.recipients.map((x) => x.phone), ['3001234567', '3105550101']);
      expect(t.recipients.last.name, isNull);
      expect(t.hasFailures, isTrue);
      expect(t.heightM, 1.74);
    });

    test('sin permiso de ubicación no empieza', () async {
      final w = TrackingWorld(granted: false);
      expect(
        failure(await w.start(const StartTrackingParams(contacts: [marta]))),
        TrackingFailureType.locationPermissionMissing,
      );
      expect(await w.openSettings(), isTrue);
    });

    test('con otro activo pide cerrarlo; reemplazar lo cierra', () async {
      final w = TrackingWorld(activeElsewhere: true);
      expect(
        failure(await w.start(const StartTrackingParams(contacts: [marta]))),
        TrackingFailureType.alreadyActive,
      );
      final r = await w.start(
        const StartTrackingParams(contacts: [marta], replace: true),
      );
      expect(r, isA<Ok<LiveTracking>>());
    });

    test('modelos: JSON de ida y vuelta', () {
      final m = LiveTrackingModel(
        id: 't',
        startedAt: testNow,
        heightM: 1.74,
        recipients: const [TrackingRecipientModel(phone: '3001234567')],
      );
      final back = LiveTrackingModel.fromJson(m.toJson()).toEntity();
      expect(back.recipients.single.phone, '3001234567');
      expect(m.toJson(), containsPair('height_m', 1.74));
    });
  });

  group('TrackingBloc', () {
    Future<TrackingBloc> started(TrackingWorld w) async {
      final bloc = w.bloc();
      final ready = until(bloc.stream, (s) => s.status == TrackingStatus.setup);
      bloc.add(const TrackingStarted());
      await ready;
      return bloc;
    }

    test('sin elegir: «Aceptar» muestra el error y no empieza', () async {
      final bloc = await started(TrackingWorld());
      final errors = until(bloc.stream, (s) => s.showErrors);
      bloc.add(const TrackingAcceptPressed());
      final s = await errors;
      expect(s.recipientsError, TrackingFieldError.noRecipient);
      expect(s.status, TrackingStatus.setup);

      bloc.add(const TrackingOtherNumberChanged('210'));
      final invalid = await until(bloc.stream, (s) => s.otherNumber == '210');
      expect(invalid.phoneError, TrackingFieldError.phoneInvalid);
      expect(invalid.recipientsError, isNull);
      await bloc.close();
    });

    test('elegir, aceptar, envío fallido y cortar', () async {
      final bloc = await started(TrackingWorld(failingPhones: {'3105550101'}));
      bloc
        ..add(const TrackingContactToggled('c1'))
        ..add(const TrackingOtherNumberChanged('310 555 0101'));
      final valid = await until(bloc.stream, (s) => s.otherNumber.isNotEmpty);
      expect(valid.isValid, isTrue);
      expect(valid.selectedContacts.single.name, 'Marta Gómez');

      final sharing = until(
        bloc.stream,
        (s) => s.status == TrackingStatus.sharing,
      );
      bloc.add(const TrackingAcceptPressed());
      expect((await sharing).tracking!.hasFailures, isTrue);

      final stopped = until(bloc.stream, (s) => s.noticeId == 1);
      bloc.add(const TrackingStopPressed());
      final s = await stopped;
      expect(s.notice, TrackingNotice.stopped);
      expect(s.status, TrackingStatus.setup);
      expect(s.tracking, isNull);
      await bloc.close();
    });

    test('falta el permiso: «Ir a Ajustes» y empieza al volver', () async {
      final bloc = await started(TrackingWorld(granted: false));
      bloc.add(const TrackingContactToggled('c1'));
      final missing = until(
        bloc.stream,
        (s) => s.status == TrackingStatus.permissionMissing,
      );
      bloc.add(const TrackingAcceptPressed());
      await missing;

      final sharing = until(
        bloc.stream,
        (s) => s.status == TrackingStatus.sharing,
      );
      bloc.add(const TrackingSettingsRequested());
      await sharing;
      await bloc.close();
    });

    test(
      'seguimiento activo en otro lado: modal y «Cerrar el primero»',
      () async {
        final bloc = await started(TrackingWorld(activeElsewhere: true));
        bloc.add(const TrackingContactToggled('c1'));
        final modal = until(bloc.stream, (s) => s.noticeId == 1);
        bloc.add(const TrackingAcceptPressed());
        expect((await modal).notice, TrackingNotice.alreadyActive);

        final sharing = until(
          bloc.stream,
          (s) => s.status == TrackingStatus.sharing,
        );
        bloc.add(const TrackingReplaceConfirmed());
        await sharing;
        await bloc.close();
      },
    );

    test('al volver a abrir muestra el seguimiento activo', () async {
      final w = TrackingWorld();
      await w.start(const StartTrackingParams(contacts: [marta]));
      final bloc = w.bloc();
      final sharing = until(
        bloc.stream,
        (s) => s.status == TrackingStatus.sharing,
      );
      bloc.add(const TrackingStarted());
      await sharing;
      await bloc.close();
    });
  });
}
