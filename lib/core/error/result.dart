import 'failure.dart';

/// Resultado de una operación de dominio: [Ok] con el valor o [Err] con el
/// [Failure]. Los casos de uso nunca lanzan excepciones hacia presentación.
sealed class Result<T> {
  const Result();

  /// Ejecuta [ok] o [err] según el caso.
  R fold<R>(R Function(T value) ok, R Function(Failure failure) err) =>
      switch (this) {
        Ok<T>(:final value) => ok(value),
        Err<T>(:final failure) => err(failure),
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
