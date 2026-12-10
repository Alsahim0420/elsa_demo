part of 'terms_bloc.dart';

sealed class TermsEvent {
  const TermsEvent();
}

final class TermsToggled extends TermsEvent {
  const TermsToggled(this.accepted);
  final bool accepted;
}

/// «Aceptar y continuar» o «Reintentar».
final class TermsSubmitted extends TermsEvent {
  const TermsSubmitted();
}
