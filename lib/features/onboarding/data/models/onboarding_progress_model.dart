import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/getting_started.dart';
import '../../domain/entities/integration.dart';
import '../../domain/entities/onboarding_progress.dart';
import 'basic_profile_model.dart';
import 'training_draft_model.dart';
import 'training_plan_summary_model.dart';

part 'onboarding_progress_model.g.dart';

/// Progreso tal como se guarda en el equipo y en el servidor.
@JsonSerializable(
  fieldRename: FieldRename.snake,
  explicitToJson: true,
  includeIfNull: false,
)
class OnboardingProgressModel {
  const OnboardingProgressModel({
    this.entryCompleted = false,
    this.pendingDestination,
    this.integrations = const {},
    this.basicProfile = const BasicProfileModel(),
    this.gettingStartedSeen = false,
    this.gettingStartedHidden = false,
    this.draft,
    this.plan,
  });

  factory OnboardingProgressModel.fromJson(Map<String, dynamic> json) =>
      _$OnboardingProgressModelFromJson(json);

  factory OnboardingProgressModel.fromEntity(OnboardingProgress p) =>
      OnboardingProgressModel(
        entryCompleted: p.entryCompleted,
        pendingDestination: p.pendingDestination,
        integrations: p.integrations,
        basicProfile: BasicProfileModel.fromEntity(p.basicProfile),
        gettingStartedSeen: p.gettingStarted.seen,
        gettingStartedHidden: p.gettingStarted.hidden,
        draft: p.draft == null ? null : TrainingDraftModel.fromEntity(p.draft!),
        plan: p.plan == null
            ? null
            : TrainingPlanSummaryModel.fromEntity(p.plan!),
      );

  final bool entryCompleted;
  final String? pendingDestination;
  final Map<Integration, ConnectionStatus> integrations;
  final BasicProfileModel basicProfile;
  final bool gettingStartedSeen;
  final bool gettingStartedHidden;
  final TrainingDraftModel? draft;
  final TrainingPlanSummaryModel? plan;

  Map<String, dynamic> toJson() => _$OnboardingProgressModelToJson(this);

  OnboardingProgress toEntity() => OnboardingProgress(
    entryCompleted: entryCompleted,
    pendingDestination: pendingDestination,
    integrations: integrations,
    basicProfile: basicProfile.toEntity(),
    gettingStarted: GettingStartedPrefs(
      seen: gettingStartedSeen,
      hidden: gettingStartedHidden,
    ),
    draft: draft?.toEntity(),
    plan: plan?.toEntity(),
  );
}
