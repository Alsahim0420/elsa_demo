import 'dart:io';

import 'package:app_elsa_360/core/error/result.dart';
import 'package:app_elsa_360/features/auth/data/datasources/auth_exception.dart';
import 'package:app_elsa_360/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/cognito/cognito_token_storage.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_auth_remote_data_source.dart';
import 'package:app_elsa_360/features/auth/data/datasources/fake_social_auth_data_source.dart';
import 'package:app_elsa_360/features/auth/data/models/auth_session_model.dart';
import 'package:app_elsa_360/features/auth/data/models/auth_user_model.dart';
import 'package:app_elsa_360/features/auth/data/models/cognito_tokens_model.dart';
import 'package:app_elsa_360/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_failure.dart';
import 'package:app_elsa_360/features/auth/domain/entities/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

/// Servidor simulado que puede quedarse sin conexión.
class OfflineAuthRemote extends FakeAuthRemoteDataSource {
  OfflineAuthRemote() : super(latency: Duration.zero);

  bool offline = false;
  AuthSessionModel? serverSession;

  @override
  Future<AuthSessionModel> currentSession() async {
    if (offline) throw const AuthException(AuthException.network);
    return serverSession ?? await super.currentSession();
  }
}

const laura = AuthSessionModel(
  status: AuthStatusModel.authenticated,
  user: AuthUserModel(
    id: 'u-laura',
    email: 'laura.gomez@ejemplo.co',
    name: 'Laura Gómez',
  ),
);

void main() {
  late OfflineAuthRemote remote;
  late InMemoryAuthLocalDataSource local;

  AuthRepositoryImpl build() => AuthRepositoryImpl(
    remote: remote,
    social: const FakeSocialAuthDataSource(latency: Duration.zero),
    local: local,
  );

  setUp(() {
    remote = OfflineAuthRemote();
    local = InMemoryAuthLocalDataSource();
  });

  group('repositorio offline first', () {
    test('entrar guarda la sesión en el teléfono', () async {
      await build().signInWithEmail(
        email: 'laura.gomez@ejemplo.co',
        password: 'elsa1234',
      );
      final saved = await local.readSession();
      expect(saved!.status, AuthStatusModel.authenticated);
      expect(saved.user!.name, 'Laura Gómez');
    });

    test('al abrir sin conexión entra con la sesión guardada', () async {
      await local.writeSession(laura);
      remote.offline = true;
      final repo = build();
      final published = <AuthStatus>[];
      repo.sessionChanges.listen((s) => published.add(s.status));

      final result = await repo.restoreSession();

      expect(result, isA<Ok<AuthSession>>());
      expect(repo.currentSession.status, AuthStatus.authenticated);
      expect(repo.currentSession.user!.firstName, 'Laura');
      await Future<void>.delayed(Duration.zero);
      expect(published, [AuthStatus.authenticated]);
      expect(await local.readSession(), isNotNull);
    });

    test(
      'con conexión publica primero lo guardado y luego el servidor',
      () async {
        await local.writeSession(laura);
        remote.serverSession = const AuthSessionModel(
          status: AuthStatusModel.deactivated,
          user: AuthUserModel(id: 'u-laura', email: 'l@e.co', name: 'Laura'),
        );
        final repo = build();
        final published = <AuthStatus>[];
        repo.sessionChanges.listen((s) => published.add(s.status));

        await repo.restoreSession();
        await Future<void>.delayed(Duration.zero);

        expect(published, [AuthStatus.authenticated, AuthStatus.deactivated]);
        expect(
          (await local.readSession())!.status,
          AuthStatusModel.deactivated,
        );
      },
    );

    test(
      'si el servidor dice que no hay sesión, se borra la guardada',
      () async {
        await local.writeSession(laura);
        final repo = build();
        await repo.restoreSession();

        expect(repo.currentSession.status, AuthStatus.unauthenticated);
        expect(await local.readSession(), isNull);
      },
    );

    test(
      'sin conexión y sin nada guardado: sin sesión y error de red',
      () async {
        remote.offline = true;
        final repo = build();
        final result = await repo.restoreSession();

        expect(
          (result as Err).failure,
          const AuthFailure(AuthFailureType.network),
        );
        expect(repo.currentSession.status, AuthStatus.unauthenticated);
      },
    );

    test('el registro pendiente sobrevive a cerrar la app', () async {
      await build().signUp(
        name: 'Ana Torres',
        email: 'ana@ejemplo.co',
        password: 'larga-y-facil',
      );
      // Al volver a abrir, el servidor no sabe del registro pendiente.
      final repo = build();
      await repo.restoreSession();

      expect(repo.currentSession.status, AuthStatus.pendingVerification);
      expect(repo.currentSession.pendingEmail, 'ana@ejemplo.co');
    });

    test('salir borra la sesión guardada', () async {
      final repo = build();
      await repo.signInWithEmail(
        email: 'laura.gomez@ejemplo.co',
        password: 'elsa1234',
      );
      await repo.signOut();
      expect(await local.readSession(), isNull);
    });

    test('si el teléfono no puede guardar, igual se entra', () async {
      final repo = AuthRepositoryImpl(
        remote: remote,
        social: const FakeSocialAuthDataSource(latency: Duration.zero),
        local: BrokenLocal(),
      );
      final result = await repo.signInWithEmail(
        email: 'laura.gomez@ejemplo.co',
        password: 'elsa1234',
      );
      expect(result, isA<Ok<AuthSession>>());
      expect((await repo.restoreSession()), isA<Ok<AuthSession>>());
    });
  });

  group('Hive', () {
    late Directory dir;
    late Box<String> box;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('elsa_hive_');
      Hive.init(dir.path);
      box = await Hive.openBox<String>(
        'auth',
        encryptionCipher: HiveAesCipher(Hive.generateSecureKey()),
      );
    });

    tearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('la sesión se guarda, se lee y se borra', () async {
      final store = HiveAuthLocalDataSource(() async => box);
      expect(await store.readSession(), isNull);

      await store.writeSession(laura);
      final read = await store.readSession();
      expect(read!.user!.email, 'laura.gomez@ejemplo.co');

      await store.clear();
      expect(await store.readSession(), isNull);
    });

    test('un valor dañado se descarta', () async {
      await box.put('session', '{no es json');
      final store = HiveAuthLocalDataSource(() async => box);
      expect(await store.readSession(), isNull);
      expect(box.containsKey('session'), isFalse);
    });

    test(
      'los tokens viejos del almacenamiento seguro se mudan a Hive',
      () async {
        final legacy = InMemoryCognitoTokenStorage()
          ..tokens = const CognitoTokensModel(
            idToken: 'id',
            accessToken: 'access',
            refreshToken: 'refresh',
          );
        final store = HiveCognitoTokenStorage(() async => box, legacy: legacy);

        final read = await store.read();
        expect(read!.refreshToken, 'refresh');
        expect(legacy.tokens, isNull);
        expect(box.get('tokens'), contains('refresh'));

        await store.clear();
        expect(await store.read(), isNull);
      },
    );
  });
}

class BrokenLocal implements AuthLocalDataSource {
  @override
  Future<void> clear() => Future.error(StateError('disco lleno'));

  @override
  Future<AuthSessionModel?> readSession() => Future.error(StateError('x'));

  @override
  Future<void> writeSession(AuthSessionModel session) =>
      Future.error(StateError('disco lleno'));
}
