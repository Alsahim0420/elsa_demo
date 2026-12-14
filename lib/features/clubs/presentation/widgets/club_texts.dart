import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../domain/entities/club.dart';
import '../../domain/validators/club_validators.dart';

ImageProvider? clubImage(String? url) => url == null ? null : NetworkImage(url);

String clubSportLabel(AppStrings s, ClubSport sport) =>
    s.clubSport(running: sport == ClubSport.running);

/// Mi Perfil usa el «Admin» corto de su tablero.
String clubRoleLabel(AppStrings s, ClubRole role, {bool short = false}) =>
    switch (role) {
      ClubRole.member => s.clubMember,
      ClubRole.admin => short ? s.profileClubAdmin : s.clubAdmin,
    };

/// «Ciclismo · 184 miembros», con «· Miembro» en «Mis clubes» (CLUB-022).
String clubRowDetail(AppStrings s, Club c) => [
  clubSportLabel(s, c.sport),
  s.clubMembers(c.memberCount),
  if (c.isMember) clubRoleLabel(s, c.role),
].join(' · ');

/// «Público · 184 miembros · Miembro». De un club privado, quien no está
/// dentro solo ve «Privado».
String clubHeaderDetail(AppStrings s, Club c) => c.isPrivate && !c.isMember
    ? s.clubPrivate
    : [
        c.isPrivate ? s.clubPrivate : s.clubPublic,
        s.clubMembers(c.memberCount),
        if (c.isMember) clubRoleLabel(s, c.role),
      ].join(' · ');

String? clubFieldError(
  AppStrings s,
  ClubFieldError? e, {
  int min = 1,
  int max = 0,
}) => switch (e) {
  null => null,
  ClubFieldError.empty => s.validationRequired,
  ClubFieldError.tooShort => s.tooShort(min),
  ClubFieldError.tooLong => s.tooLong(max),
  ClubFieldError.invalidDate => s.clubInvalidDate,
  ClubFieldError.pastDate => s.clubPastDate,
  ClubFieldError.endBeforeStart => s.clubEndBeforeStart,
  ClubFieldError.invalidNumber => s.clubInvalidGoal,
  // Lo muestra el formulario: cambia entre foto y ruta.
  ClubFieldError.mediaMissing => null,
};
