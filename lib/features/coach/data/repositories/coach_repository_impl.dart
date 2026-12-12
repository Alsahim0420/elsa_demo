import '../../../../core/error/result.dart';
import '../../domain/entities/coach_agent.dart';
import '../../domain/entities/coach_context.dart';
import '../../domain/entities/coach_conversation.dart';
import '../../domain/entities/coach_failure.dart';
import '../../domain/entities/coach_message.dart';
import '../../domain/entities/coach_reply.dart';
import '../../domain/entities/plan_adjustment.dart';
import '../../domain/repositories/coach_repository.dart';
import '../datasources/coach_exception.dart';
import '../datasources/coach_remote_data_source.dart';
import '../models/coach_models.dart';

class CoachRepositoryImpl implements CoachRepository {
  CoachRepositoryImpl({required this._remote, CoachContextReader? context})
    : _context = context ?? _noContext;

  final CoachRemoteDataSource _remote;
  final CoachContextReader _context;

  static Future<CoachContext> _noContext(CoachOrigin o, String? s) async =>
      CoachContext(origin: o);

  /// El contexto es opcional: si no se puede leer, se manda el mínimo.
  Future<CoachContext> _read(CoachOrigin origin, String? sessionId) async {
    try {
      return await _context(origin, sessionId);
    } catch (_) {
      return CoachContext(origin: origin);
    }
  }

  static CoachFailure _failure(Object e, CoachFailureType fallback) =>
      switch (e) {
        CoachException(code: CoachException.offline) => const CoachFailure(
          CoachFailureType.offline,
        ),
        CoachException(code: CoachException.rejected) => const CoachFailure(
          CoachFailureType.rejected,
        ),
        CoachException(code: CoachException.interrupted) => const CoachFailure(
          CoachFailureType.interrupted,
        ),
        CoachException(code: CoachException.quotaExceeded, :final quota) =>
          CoachFailure(
            CoachFailureType.quotaExceeded,
            quota: quota?.toEntity(),
          ),
        CoachException() => CoachFailure(fallback),
        _ => const CoachFailure(CoachFailureType.unknown),
      };

  @override
  Future<Result<List<CoachAgent>>> getTeam() async {
    try {
      return Ok([for (final a in await _remote.fetchTeam()) a.toEntity()]);
    } catch (e) {
      return Err(_failure(e, CoachFailureType.loadFailed));
    }
  }

  @override
  Future<Result<CoachConversation>> openConversation(String agentId) async {
    try {
      final ctx = await _read(CoachOrigin.tab, null);
      final m = await _remote.fetchConversation(agentId, premium: ctx.premium);
      return Ok(m.toEntity());
    } catch (e) {
      return Err(_failure(e, CoachFailureType.loadFailed));
    }
  }

  @override
  Future<Result<CoachMessage>> chooseStyle(
    String agentId,
    CoachStyle style,
  ) async {
    try {
      return Ok((await _remote.saveStyle(agentId, style)).toEntity());
    } catch (e) {
      return Err(_failure(e, CoachFailureType.unknown));
    }
  }

  @override
  Stream<CoachReplyEvent> send(CoachSendRequest request) async* {
    try {
      final ctx = await _read(request.origin, request.sessionId);
      final model = CoachSendRequestModel(
        agentId: request.agentId,
        messageId: request.messageId,
        text: request.text,
        origin: request.origin,
        premium: ctx.premium,
        firstName: ctx.firstName,
        session: ctx.session == null
            ? null
            : CoachSessionContextModel.fromEntity(ctx.session!),
      );
      await for (final chunk in _remote.sendMessage(model)) {
        if (chunk.toEvent() case final CoachReplyEvent event) yield event;
      }
    } catch (e) {
      yield CoachReplyFailed(_failure(e, CoachFailureType.interrupted));
    }
  }

  @override
  Future<void> cancel(String agentId) async {
    try {
      await _remote.cancel(agentId);
    } catch (_) {
      // Ya se dejó de escuchar: no hay nada más que hacer.
    }
  }

  @override
  Future<Result<void>> recordProposal(
    String agentId,
    String proposalId,
    ProposalStatus status,
  ) async {
    try {
      await _remote.updateProposal(agentId, proposalId, status);
      return const Ok(null);
    } catch (e) {
      return Err(_failure(e, CoachFailureType.unknown));
    }
  }

  @override
  Future<Result<void>> clearHistory(String agentId) async {
    try {
      await _remote.deleteHistory(agentId);
      return const Ok(null);
    } catch (e) {
      return Err(_failure(e, CoachFailureType.deleteFailed));
    }
  }
}
