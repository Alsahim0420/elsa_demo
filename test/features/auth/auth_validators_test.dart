import 'package:app_elsa_360/features/auth/domain/validators/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('vacío o con espacios', () {
      expect(AuthValidators.email(''), ValidationError.emailEmpty);
      expect(AuthValidators.email('   '), ValidationError.emailEmpty);
    });

    test('formatos inválidos', () {
      for (final v in [
        'laura',
        'laura@',
        '@ejemplo.co',
        'laura@ejemplo',
        'laura gomez@ejemplo.co',
        'laura@ejemplo.c',
      ]) {
        expect(
          AuthValidators.email(v),
          ValidationError.emailInvalid,
          reason: v,
        );
      }
    });

    test('formatos válidos (ignora espacios al borde)', () {
      for (final v in [
        'laura.gomez@ejemplo.co',
        'tu@email.com',
        'a+b@sub.dominio.com.co',
        '  laura@ejemplo.co ',
      ]) {
        expect(AuthValidators.email(v), isNull, reason: v);
      }
    });
  });

  group('contraseña', () {
    test('al entrar solo se pide que no esté vacía', () {
      expect(AuthValidators.loginPassword(''), ValidationError.passwordEmpty);
      expect(AuthValidators.loginPassword('x'), isNull);
    });

    test('nueva: mínimo 8 caracteres', () {
      expect(AuthValidators.newPassword(''), ValidationError.passwordEmpty);
      expect(
        AuthValidators.newPassword('1234567'),
        ValidationError.passwordTooShort,
      );
      expect(AuthValidators.newPassword('12345678'), isNull);
    });

    test('confirmación', () {
      expect(
        AuthValidators.confirmPassword('elsa1234', ''),
        ValidationError.passwordEmpty,
      );
      expect(
        AuthValidators.confirmPassword('elsa1234', 'elsa12345'),
        ValidationError.passwordsMismatch,
      );
      expect(AuthValidators.confirmPassword('elsa1234', 'elsa1234'), isNull);
    });
  });

  test('nombre', () {
    expect(AuthValidators.name(''), ValidationError.nameEmpty);
    expect(AuthValidators.name('  '), ValidationError.nameEmpty);
    expect(AuthValidators.name('Carlos Rueda'), isNull);
  });

  test('código de 6 dígitos', () {
    expect(AuthValidators.code(''), ValidationError.codeInvalid);
    expect(AuthValidators.code('12345'), ValidationError.codeInvalid);
    expect(AuthValidators.code('1234567'), ValidationError.codeInvalid);
    expect(AuthValidators.code('12a456'), ValidationError.codeInvalid);
    expect(AuthValidators.code('482913'), isNull);
  });

  test('términos', () {
    expect(AuthValidators.terms(false), ValidationError.termsRequired);
    expect(AuthValidators.terms(true), isNull);
  });
}
