import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/validators/profile_validators.dart';
import '../bloc/personal_data/personal_data_bloc.dart';
import '../bloc/profile_form_status.dart';
import '../widgets/profile_field.dart';
import '../widgets/profile_form_scaffold.dart';
import '../widgets/profile_texts.dart';

/// `PER-007 · Datos personales`. Fecha de nacimiento, sexo y nivel son los
/// mismos datos que pide el onboarding (el perfil es la fuente única).
class PersonalDataPage extends StatelessWidget {
  const PersonalDataPage({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => sl<PersonalDataBloc>()..add(const PersonalDataStarted()),
    child: _PersonalDataView(onToggleTheme: onToggleTheme),
  );
}

class _PersonalDataView extends StatelessWidget {
  const _PersonalDataView({this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<PersonalDataBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<PersonalDataBloc, PersonalDataState>(
          listenWhen: (a, b) =>
              a.status != b.status && b.status == ProfileFormStatus.saved,
          listener: (context, state) => popWithOutcome(context, state.outcome),
        ),
        BlocListener<PersonalDataBloc, PersonalDataState>(
          listenWhen: (a, b) => a.saveFailedId != b.saveFailedId,
          listener: (context, _) => showSaveError(context),
        ),
        BlocListener<PersonalDataBloc, PersonalDataState>(
          listenWhen: (a, b) => a.photoSoonId != b.photoSoonId,
          listener: (context, _) =>
              showElsaToast(context, message: s.comingSoon),
        ),
      ],
      child: BlocBuilder<PersonalDataBloc, PersonalDataState>(
        builder: (context, state) => ProfileFormScaffold(
          title: s.personalDataTitle,
          status: state.status,
          dirty: state.isDirty,
          onToggleTheme: onToggleTheme,
          onRetry: () => bloc.add(const PersonalDataStarted()),
          onSave: () => bloc.add(const PersonalDataSubmitted()),
          child: _Form(state: state),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({required this.state});

  final PersonalDataState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<PersonalDataBloc>();
    final f = state.form;
    void edit(PersonalForm form) => bloc.add(PersonalDataEdited(form));
    String? err(ProfileError? e) => profileErrorText(s, e);
    final today = state.today;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Photo(state: state),
        const ProfileGap(large: true),
        ProfileField(
          label: s.fullNameLabel,
          value: f.fullName,
          errorText: err(state.nameError),
          onChanged: (v) => edit(f.copyWith(fullName: v)),
        ),
        const ProfileGap(),
        ProfileField(
          label: s.phoneLabel,
          value: f.phone,
          placeholder: s.phonePlaceholder,
          keyboardType: TextInputType.phone,
          errorText: err(state.phoneError),
          onChanged: (v) => edit(f.copyWith(phone: v)),
        ),
        const ProfileGap(),
        ElsaSelectField<String>(
          label: s.countryLabel,
          options: countryOptions(s, f.country),
          selected: f.country.isEmpty ? null : f.country,
          placeholder: s.selectPlaceholder,
          onChanged: (v) => edit(f.copyWith(country: v)),
        ),
        const ProfileGap(),
        ProfileField(
          label: s.cityLabel,
          value: f.city,
          onChanged: (v) => edit(f.copyWith(city: v)),
        ),
        const ProfileGap(),
        ProfileDateField(
          label: s.birthDateLabel,
          value: f.birthDate,
          calendarLabel: s.birthDateLabel,
          errorText: err(state.birthDateError),
          firstDate: DateTime(today.year - ProfileValidators.maxAge),
          lastDate: DateTime(
            today.year - ProfileValidators.minAge,
            today.month,
            today.day,
          ),
          onChanged: (v) => edit(f.copyWith(birthDate: v)),
        ),
        const ProfileGap(),
        ElsaFieldLabel(s.sexLabel),
        const SizedBox(height: ElsaSpace.space2),
        ElsaOptionGroup(
          options: sexOptions(s),
          selected: f.sex,
          semanticLabel: s.sexLabel,
          onChanged: (v) => edit(f.copyWith(sex: v)),
        ),
        const ProfileGap(),
        // Propuesto: el nivel no está en PER-007; es el del onboarding.
        ElsaFieldLabel(s.levelLabel),
        const SizedBox(height: ElsaSpace.space2),
        ElsaOptionGroup(
          options: levelOptions(s),
          selected: f.level,
          semanticLabel: s.levelLabel,
          onChanged: (v) => edit(f.copyWith(level: v)),
        ),
        const ProfileGap(),
        ElsaSelectField(
          label: s.documentTypeLabel,
          options: documentTypeOptions(s),
          selected: f.documentType,
          placeholder: s.selectPlaceholder,
          onChanged: (v) => edit(f.copyWith(documentType: v)),
        ),
        const ProfileGap(),
        ProfileField(
          label: s.documentNumberLabel,
          value: f.documentNumber,
          keyboardType: TextInputType.number,
          errorText: err(state.documentError),
          onChanged: (v) => edit(f.copyWith(documentNumber: v)),
        ),
        const ProfileGap(),
        ElsaSelectField(
          label: s.bloodTypeLabel,
          options: bloodTypeOptions(s),
          selected: f.bloodType,
          placeholder: s.selectPlaceholder,
          onChanged: (v) => edit(f.copyWith(bloodType: v)),
        ),
        const ProfileGap(large: true),
        Semantics(
          header: true,
          child: Text(s.emergencyContactTitle, style: context.elsaText.titleMd),
        ),
        const ProfileGap(),
        ProfileField(
          label: s.contactNameLabel,
          value: f.contactName,
          errorText: err(state.contactNameError),
          onChanged: (v) => edit(f.copyWith(contactName: v)),
        ),
        const ProfileGap(),
        ProfileField(
          label: s.contactPhoneLabel,
          value: f.contactPhone,
          placeholder: s.phonePlaceholder,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          errorText: err(state.contactPhoneError),
          onChanged: (v) => edit(f.copyWith(contactPhone: v)),
        ),
      ],
    );
  }
}

/// Avatar con iniciales (o la foto) y «Toca para cambiar foto». Elegir y
/// subir la foto queda detrás de `ProfilePhotoSource` (sin paquete de
/// cámara todavía: dice «Muy pronto»).
class _Photo extends StatelessWidget {
  const _Photo({required this.state});

  final PersonalDataState state;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;
    final bloc = context.read<PersonalDataBloc>();
    final url = state.photoUrl;
    final uploading = state.photoStatus == PhotoStatus.uploading;
    void pick() => bloc.add(const PersonalDataPhotoRequested());
    return Column(
      children: [
        ElsaAvatar(
          name: state.form.fullName,
          size: ElsaAvatar.large,
          image: url == null ? null : NetworkImage(url),
          onEdit: uploading ? null : pick,
        ),
        const SizedBox(height: ElsaSpace.space2),
        ElsaPressable(
          onTap: uploading ? null : pick,
          semanticLabel: uploading ? s.photoUploading : s.changePhoto,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.all(ElsaSpace.space1),
            child: Text(
              uploading ? s.photoUploading : s.changePhoto,
              style: context.elsaText.bodySmMedium.copyWith(color: c.textBrand),
            ),
          ),
        ),
        if (state.photoStatus == PhotoStatus.unsupported) ...[
          const SizedBox(height: ElsaSpace.space2),
          ElsaNotice(message: s.photoUnsupported, kind: ElsaNoticeKind.danger),
        ],
      ],
    );
  }
}
