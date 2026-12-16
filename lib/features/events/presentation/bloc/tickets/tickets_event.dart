part of 'tickets_bloc.dart';

sealed class TicketsEvent {
  const TicketsEvent();
}

/// Abrir, «Reintentar» o ([quiet]) cambiaron mis entradas.
final class TicketsStarted extends TicketsEvent {
  const TicketsStarted({this.quiet = false});
  final bool quiet;
}

final class TicketsTabSelected extends TicketsEvent {
  const TicketsTabSelected(this.tab);
  final TicketsTab tab;
}
