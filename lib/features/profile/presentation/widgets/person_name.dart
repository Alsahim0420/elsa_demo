import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../auth/presentation/bloc/auth/auth_bloc.dart';
import '../bloc/profile/profile_bloc.dart';

/// Nombre de la persona para Inicio (saludo y avatares): sale del perfil
/// (fuente única) y, mientras carga, del de la sesión. Necesita
/// [ProfileBloc] y [AuthBloc] arriba. Se reconstruye cuando cambia.
String watchPersonName(BuildContext context, {bool firstOnly = false}) {
  final fromProfile = context.select(
    (ProfileBloc b) => b.state.profile?.personal.fullName ?? '',
  );
  final fromSession = context.select((AuthBloc b) => b.state.user?.name ?? '');
  final name = fromProfile.trim().isNotEmpty ? fromProfile : fromSession;
  return firstOnly ? name.trim().split(RegExp(r'\s+')).first : name;
}
