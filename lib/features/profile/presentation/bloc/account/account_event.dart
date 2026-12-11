part of 'account_bloc.dart';

sealed class AccountEvent {
  const AccountEvent();
}

/// Confirmó «Cerrar sesión».
final class AccountSignOutRequested extends AccountEvent {
  const AccountSignOutRequested();
}

/// Confirmó «Desactivar cuenta».
final class AccountDeactivateRequested extends AccountEvent {
  const AccountDeactivateRequested();
}

/// Confirmó «Eliminar cuenta».
final class AccountDeleteRequested extends AccountEvent {
  const AccountDeleteRequested();
}
