import '../entities/coach_reply.dart';
import '../repositories/coach_repository.dart';
import 'send_coach_message.dart';

/// «Reenviar»: manda otra vez el mismo mensaje (mismo id, el backend no lo
/// duplica).
class RetryCoachMessage {
  const RetryCoachMessage(this._send);
  final SendCoachMessage _send;

  Stream<CoachReplyEvent> call(CoachSendRequest request) => _send(request);
}
