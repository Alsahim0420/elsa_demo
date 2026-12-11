part of 'account_bloc.dart';

enum AccountAction { signOut, deactivate, delete }

final class AccountState {
  const AccountState({this.busy, this.failureId = 0});

  /// La acción en curso (su fila muestra que espera).
  final AccountAction? busy;

  /// Sube con cada error (aviso emergente).
  final int failureId;
}
