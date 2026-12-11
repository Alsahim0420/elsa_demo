import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../auth/domain/usecases/deactivate_account.dart';
import '../../../../auth/domain/usecases/delete_account.dart';
import '../../../../auth/domain/usecases/sign_out.dart';

part 'account_event.dart';
part 'account_state.dart';

/// Acciones de la cuenta en Editar perfil (propuestas). Pasan por los casos
/// de uso de auth: la sesión cambia y la redirección de la app lleva a
/// Entrada (`/login`) o a «Cuenta desactivada».
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc({
    required this._signOut,
    required this._deactivate,
    required this._delete,
  }) : super(const AccountState()) {
    on<AccountSignOutRequested>(
      (e, emit) => _run(emit, AccountAction.signOut, _signOut.call),
    );
    on<AccountDeactivateRequested>(
      (e, emit) => _run(emit, AccountAction.deactivate, _deactivate.call),
    );
    on<AccountDeleteRequested>(
      (e, emit) => _run(emit, AccountAction.delete, _delete.call),
    );
  }

  final SignOut _signOut;
  final DeactivateAccount _deactivate;
  final DeleteAccount _delete;

  Future<void> _run<T>(
    Emitter<AccountState> emit,
    AccountAction action,
    Future<Result<T>> Function(NoParams) useCase,
  ) async {
    if (state.busy != null) return;
    emit(AccountState(busy: action, failureId: state.failureId));
    final result = await useCase(const NoParams());
    emit(
      AccountState(
        failureId: result is Err<T> ? state.failureId + 1 : state.failureId,
      ),
    );
  }
}
