import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/basic_profile.dart';
import '../../domain/entities/getting_started.dart';
import '../../domain/entities/integration.dart';
import '../../domain/entities/onboarding_failure.dart';
import '../../domain/entities/training.dart';
import '../../domain/validators/onboarding_validators.dart';

/// Textos de los enums del onboarding.
extension OnboardingTexts on AppStrings {
  String integrationName(Integration i) => switch (i) {
    Integration.garmin => integrationGarmin,
    Integration.strava => integrationStrava,
    Integration.polar => integrationPolar,
    Integration.wahoo => integrationWahoo,
    Integration.hammerhead => integrationHammerhead,
    Integration.appleHealth => integrationAppleHealth,
  };

  String stepLabel(GettingStartedStep step) => switch (step) {
    GettingStartedStep.completeProfile => stepCompleteProfile,
    GettingStartedStep.syncDevices => stepSyncDevices,
    GettingStartedStep.aiTeam => stepAiTeam,
    GettingStartedStep.seasonGoals => stepSeasonGoals,
    GettingStartedStep.connectPeople => stepConnectPeople,
    GettingStartedStep.joinCommunities => stepJoinCommunities,
    GettingStartedStep.nearbyEvents => stepNearbyEvents,
    GettingStartedStep.nutrition => stepNutrition,
  };

  Map<Sex, String> get sexOptions => {Sex.male: sexMale, Sex.female: sexFemale};

  Map<SportLevel, String> get levelOptions => {
    SportLevel.beginner: levelBeginner,
    SportLevel.intermediate: levelIntermediate,
    SportLevel.advanced: levelAdvanced,
  };

  Map<Sport, String> get sportOptions => {
    Sport.cycling: sportCycling,
    Sport.running: sportRunning,
  };

  String intentName(TrainingIntent i) => switch (i) {
    TrainingIntent.race => intentRace,
    TrainingIntent.iconicClimb => intentIconicClimb,
    TrainingIntent.improveSkill => intentImproveSkill,
    TrainingIntent.keepFit => intentKeepFit,
  };

  String wizardTitle(WizardStep step) => switch (step) {
    WizardStep.goal => wizardGoalTitle,
    WizardStep.aboutYou => wizardAboutYouTitle,
    WizardStep.availability => wizardAvailabilityTitle,
    WizardStep.summary => wizardSummaryTitle,
  };

  String? onboardingError(OnboardingError? e) => switch (e) {
    null => null,
    OnboardingError.required => validationRequired,
    OnboardingError.dateInvalid => validationDateInvalid,
    OnboardingError.tooYoung => validationTooYoung(OnboardingValidators.minAge),
    OnboardingError.weightRange => validationWeightRange(
      OnboardingValidators.minWeightKg.round(),
      OnboardingValidators.maxWeightKg.round(),
    ),
    OnboardingError.heightRange => validationHeightRange(
      OnboardingValidators.minHeightCm,
      OnboardingValidators.maxHeightCm,
    ),
    OnboardingError.goalRequired => validationGoalRequired,
    OnboardingError.daysRequired => validationDaysRequired,
  };

  /// Fallo al guardar o al conectar. [integration] nombra la que falló.
  String onboardingFailure(Failure failure, {Integration? integration}) =>
      switch (failure) {
        OnboardingFailure(type: OnboardingFailureType.connectFailed)
            when integration != null =>
          integrationConnectError(integrationName(integration)),
        OnboardingFailure(type: OnboardingFailureType.loadFailed) =>
          errorLoadGoals,
        _ => errorSaveProgress,
      };
}

/// Logos de las integraciones (Penpot · «logo 48»). Hammerhead y Apple
/// Health aún no tienen logo («por cargar»).
ImageProvider? integrationLogo(Integration i) => switch (i) {
  Integration.garmin => const AssetImage('assets/integrations/garmin.png'),
  Integration.strava => const AssetImage('assets/integrations/strava.png'),
  Integration.polar => const AssetImage('assets/integrations/polar.png'),
  Integration.wahoo => const AssetImage('assets/integrations/wahoo.png'),
  Integration.hammerhead || Integration.appleHealth => null,
};
