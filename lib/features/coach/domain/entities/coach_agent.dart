/// Especialidad de un agente del equipo IA (COA-003 · Tu equipo).
enum CoachAgentRole { coach, nutritionist, wellbeing }

/// Agente del equipo IA: Coach, Nutricionista o Bienestar.
class CoachAgent {
  const CoachAgent({required this.id, required this.name, required this.role});

  /// Id del agente principal (entrenador), el que abren «Hablar con coach».
  static const coachId = 'coach';

  final String id;
  final String name;
  final CoachAgentRole role;

  /// Inicial para el avatar.
  String get initial => name.isEmpty ? '' : name.substring(0, 1);
}

/// Estilo de coaching que elige la persona la primera vez (COA-005).
enum CoachStyle { motivator, technical, friendly, strict }

/// Desde dónde se abrió el chat: el backend lo usa como contexto.
enum CoachOrigin { tab, home, training, session }
