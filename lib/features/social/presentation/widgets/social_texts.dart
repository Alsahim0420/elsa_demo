import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../profile/domain/entities/profile.dart';
import '../../../profile/presentation/widgets/profile_texts.dart';
import '../../domain/entities/athlete.dart';
import '../../domain/entities/report_reason.dart';
import '../../domain/entities/social_failure.dart';
import '../../domain/entities/social_page.dart';
import '../../domain/entities/social_post.dart';
import '../../domain/validators/social_validators.dart';

ImageProvider? photoOf(String? url) => url == null ? null : NetworkImage(url);

Map<FeedFilter, String> feedFilterOptions(AppStrings s) => {
  FeedFilter.all: s.feedFilterAll,
  FeedFilter.clubs: s.feedFilterClubs,
  FeedFilter.cycling: s.feedFilterCycling,
  FeedFilter.running: s.feedFilterRunning,
};

Map<ReportReason, String> reportReasonOptions(AppStrings s) => {
  ReportReason.spam: s.reportSpam,
  ReportReason.harassment: s.reportHarassment,
  ReportReason.inappropriate: s.reportInappropriate,
  ReportReason.falseInformation: s.reportFalse,
  ReportReason.other: s.reportOther,
};

String visibilityBody(AppStrings s, ActivityVisibility v) => switch (v) {
  ActivityVisibility.everyone => s.visibilityEveryoneBody,
  ActivityVisibility.followers => s.visibilityFollowersBody,
  ActivityVisibility.onlyMe => s.visibilityOnlyMeBody,
};

/// «Intermedio · Colombia».
String athleteDetail(AppStrings s, Athlete a) => [
  if (a.level != null) levelLabel(s, a.level!),
  if (a.country.isNotEmpty) a.country,
].join(' · ');

(IconData, String)? postIcon(AppStrings s, SocialPost p) => switch (p.kind) {
  PostKind.achievement => (ElsaIcons.trophy, s.feedAchievement),
  PostKind.text => null,
  PostKind.activity => switch (p.sport) {
    PostSport.running => (ElsaIcons.personSimpleRun, s.feedFilterRunning),
    PostSport.cycling => (ElsaIcons.bicycle, s.feedFilterCycling),
    null => null,
  },
};

/// Las cifras que se conocen, en el orden de Penpot.
List<ElsaMetric> figureMetrics(AppStrings s, ActivityFigures f) => [
  if (f.distanceKm case final v?)
    ElsaMetric(
      label: s.feedDistance,
      value: s.profileDistance(v, miles: false),
    ),
  if (f.minutes case final v?)
    ElsaMetric(label: s.feedTime, value: s.profileDuration(v)),
  if (f.trimps case final v?) ElsaMetric(label: s.feedTrimps, value: '$v'),
  if (f.tss case final v?) ElsaMetric(label: s.feedTss, value: '$v'),
  if (f.elevationM case final v?)
    ElsaMetric(label: s.feedElevation, value: s.profileElevation(v)),
  if (f.paceSecondsPerKm case final v?)
    ElsaMetric(label: s.feedPace, value: s.feedPaceValue(v)),
];

String? socialFieldError(AppStrings s, SocialFieldError? e, int max) =>
    switch (e) {
      null => null,
      SocialFieldError.empty => s.validationRequired,
      SocialFieldError.tooLong => s.tooLong(max),
    };

String composeFailure(AppStrings s, SocialFailure f) =>
    f.type == SocialFailureType.alreadyShared
    ? s.composeAlreadyShared
    : s.composeFailed;
