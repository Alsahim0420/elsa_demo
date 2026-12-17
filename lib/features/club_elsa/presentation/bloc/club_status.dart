import '../../../../core/error/failure.dart';
import '../../domain/entities/club_elsa_failure.dart';

/// Cómo va la carga de una pantalla del Club.
enum ClubStatus { initial, loading, ready, failure }

ClubElsaFailureType failureTypeOf(Failure f) =>
    f is ClubElsaFailure ? f.type : ClubElsaFailureType.unknown;
