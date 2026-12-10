import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/auth_session.dart';
import '../../../domain/usecases/accept_terms.dart';
import '../../../domain/validators/auth_validators.dart';

part 'terms_event.dart';
part 'terms_state.dart';

/// Hoja de Términos y Privacidad.
class TermsBloc extends Bloc<TermsEvent, TermsState> {
  TermsBloc({required this._acceptTerms}) : super(const TermsState()) {
    on<TermsToggled>((e, emit) => emit(state.copyWith(accepted: e.accepted)));
    on<TermsSubmitted>(_onSubmitted);
  }

  final AcceptTerms _acceptTerms;

  Future<void> _onSubmitted(TermsSubmitted e, Emitter<TermsState> emit) async {
    emit(state.copyWith(showErrors: true));
    if (!state.isValid) return;
    emit(state.copyWith(status: TermsStatus.submitting, failure: () => null));
    final result = await _acceptTerms(const NoParams());
    switch (result) {
      case Ok<AuthSession>():
        emit(state.copyWith(status: TermsStatus.success));
      case Err<AuthSession>(:final failure):
        emit(
          state.copyWith(status: TermsStatus.failure, failure: () => failure),
        );
    }
  }
}
