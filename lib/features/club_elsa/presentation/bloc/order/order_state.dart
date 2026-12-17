part of 'order_bloc.dart';

enum OrderAction { pay, cancel, requestReturn }

final class OrderState {
  const OrderState({
    this.status = ClubStatus.initial,
    this.order,
    this.busy,
    this.done,
    this.doneId = 0,
    this.notice,
    this.noticeId = 0,
    this.reason,
    this.detail = '',
    this.reasonError,
    this.detailError,
    this.failure,
  });

  final ClubStatus status;
  final Order? order;

  /// Acción en curso.
  final OrderAction? busy;

  /// Última acción hecha (aviso de una sola vez con [doneId]).
  final OrderAction? done;
  final int doneId;
  final ClubElsaFailureType? notice;
  final int noticeId;

  // Formulario de devolución.
  final ReturnReason? reason;
  final String detail;
  final ClubFieldError? reasonError;
  final ClubFieldError? detailError;
  final ClubElsaFailureType? failure;

  OrderState copyWith({
    ClubStatus? status,
    Order? Function()? order,
    OrderAction? Function()? busy,
    OrderAction? Function()? done,
    int? doneId,
    ClubElsaFailureType? Function()? notice,
    int? noticeId,
    ReturnReason? Function()? reason,
    String? detail,
    ClubFieldError? Function()? reasonError,
    ClubFieldError? Function()? detailError,
    ClubElsaFailureType? Function()? failure,
  }) => OrderState(
    status: status ?? this.status,
    order: order != null ? order() : this.order,
    busy: busy != null ? busy() : this.busy,
    done: done != null ? done() : this.done,
    doneId: doneId ?? this.doneId,
    notice: notice != null ? notice() : this.notice,
    noticeId: noticeId ?? this.noticeId,
    reason: reason != null ? reason() : this.reason,
    detail: detail ?? this.detail,
    reasonError: reasonError != null ? reasonError() : this.reasonError,
    detailError: detailError != null ? detailError() : this.detailError,
    failure: failure != null ? failure() : this.failure,
  );
}
