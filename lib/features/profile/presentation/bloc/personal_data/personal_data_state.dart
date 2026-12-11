part of 'personal_data_bloc.dart';

enum PhotoStatus {
  idle,

  /// «Subiendo foto».
  uploading,

  /// «Formato no soportado. Usa JPG, PNG o WebP.»
  unsupported,
}

/// Lo que se escribe en Datos personales, tal cual (textos sin convertir).
final class PersonalForm {
  const PersonalForm({
    this.fullName = '',
    this.phone = '',
    this.country = '',
    this.city = '',
    this.birthDate = '',
    this.sex,
    this.level,
    this.documentType,
    this.documentNumber = '',
    this.bloodType,
    this.contactName = '',
    this.contactPhone = '',
  });

  factory PersonalForm.of(PersonalData d) => PersonalForm(
    fullName: d.fullName,
    phone: d.phone,
    country: d.country,
    city: d.city,
    birthDate: d.birthDate == null ? '' : formatDate(d.birthDate!),
    sex: d.sex,
    level: d.level,
    documentType: d.documentType,
    documentNumber: d.documentNumber,
    bloodType: d.bloodType,
    contactName: d.emergencyContact.name,
    contactPhone: d.emergencyContact.phone,
  );

  final String fullName;
  final String phone;
  final String country;
  final String city;

  /// DD/MM/AAAA.
  final String birthDate;
  final Sex? sex;
  final SportLevel? level;
  final DocumentType? documentType;
  final String documentNumber;
  final BloodType? bloodType;
  final String contactName;
  final String contactPhone;

  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  DateTime? get parsedBirthDate => ProfileValidators.parseDate(birthDate);

  /// Cambia lo que usa el plan (fecha de nacimiento, sexo o nivel).
  bool affectsPlan(PersonalForm before) =>
      birthDate != before.birthDate ||
      sex != before.sex ||
      level != before.level;

  PersonalData apply(PersonalData base) => base.copyWith(
    fullName: fullName.trim(),
    phone: phone.trim(),
    country: country,
    city: city.trim(),
    birthDate: parsedBirthDate,
    sex: sex,
    level: level,
    documentType: () => documentType,
    documentNumber: documentNumber.trim(),
    bloodType: () => bloodType,
    emergencyContact: EmergencyContact(
      name: contactName.trim(),
      phone: contactPhone.trim(),
    ),
  );

  PersonalForm copyWith({
    String? fullName,
    String? phone,
    String? country,
    String? city,
    String? birthDate,
    Sex? sex,
    SportLevel? level,
    DocumentType? documentType,
    String? documentNumber,
    BloodType? bloodType,
    String? contactName,
    String? contactPhone,
  }) => PersonalForm(
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    country: country ?? this.country,
    city: city ?? this.city,
    birthDate: birthDate ?? this.birthDate,
    sex: sex ?? this.sex,
    level: level ?? this.level,
    documentType: documentType ?? this.documentType,
    documentNumber: documentNumber ?? this.documentNumber,
    bloodType: bloodType ?? this.bloodType,
    contactName: contactName ?? this.contactName,
    contactPhone: contactPhone ?? this.contactPhone,
  );

  List<Object?> get _props => [
    fullName,
    phone,
    country,
    city,
    birthDate,
    sex,
    level,
    documentType,
    documentNumber,
    bloodType,
    contactName,
    contactPhone,
  ];

  @override
  bool operator ==(Object other) =>
      other is PersonalForm && _listEquals(other._props, _props);

  @override
  int get hashCode => Object.hashAll(_props);
}

bool _listEquals(List<Object?> a, List<Object?> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final class PersonalDataState {
  const PersonalDataState({
    required this.today,
    this.status = ProfileFormStatus.loading,
    this.base,
    this.initial = const PersonalForm(),
    this.form = const PersonalForm(),
    this.showErrors = false,
    this.saveFailedId = 0,
    this.outcome = ProfileSaveOutcome.saved,
    this.photoUrl,
    this.photoStatus = PhotoStatus.idle,
    this.photoSoonId = 0,
  });

  /// Para validar la edad.
  final DateTime today;
  final ProfileFormStatus status;

  /// Los datos guardados (lo que no está en el formulario se conserva).
  final PersonalData? base;

  /// El formulario como se cargó o se guardó por última vez.
  final PersonalForm initial;
  final PersonalForm form;
  final bool showErrors;

  /// Sube con cada error al guardar (aviso emergente).
  final int saveFailedId;
  final ProfileSaveOutcome outcome;
  final String? photoUrl;
  final PhotoStatus photoStatus;

  /// Sube cada vez que cambiar la foto aún no está disponible.
  final int photoSoonId;

  bool get isSaving => status == ProfileFormStatus.saving;
  bool get isDirty => form != initial;

  ProfileError? get nameError =>
      showErrors ? ProfileValidators.fullName(form.fullName) : null;
  ProfileError? get phoneError =>
      showErrors ? ProfileValidators.phone(form.phone) : null;
  ProfileError? get birthDateError => showErrors
      ? (form.birthDate.trim().isNotEmpty && form.parsedBirthDate == null
            ? ProfileError.dateInvalid
            : ProfileValidators.birthDate(form.parsedBirthDate, now: today))
      : null;
  ProfileError? get documentError =>
      showErrors ? ProfileValidators.document(form.documentNumber) : null;
  ProfileError? get contactNameError => showErrors
      ? ProfileValidators.contactName(form.contactName, form.contactPhone)
      : null;
  ProfileError? get contactPhoneError => showErrors
      ? ProfileValidators.contactPhone(form.contactName, form.contactPhone)
      : null;

  bool get isValid {
    final f = form;
    return ProfileValidators.fullName(f.fullName) == null &&
        ProfileValidators.phone(f.phone) == null &&
        ProfileValidators.birthDate(f.parsedBirthDate, now: today) == null &&
        ProfileValidators.document(f.documentNumber) == null &&
        ProfileValidators.contactName(f.contactName, f.contactPhone) == null &&
        ProfileValidators.contactPhone(f.contactName, f.contactPhone) == null;
  }

  PersonalDataState copyWith({
    ProfileFormStatus? status,
    PersonalData? base,
    PersonalForm? initial,
    PersonalForm? form,
    bool? showErrors,
    int? saveFailedId,
    ProfileSaveOutcome? outcome,
    String? Function()? photoUrl,
    PhotoStatus? photoStatus,
    int? photoSoonId,
  }) => PersonalDataState(
    today: today,
    status: status ?? this.status,
    base: base ?? this.base,
    initial: initial ?? this.initial,
    form: form ?? this.form,
    showErrors: showErrors ?? this.showErrors,
    saveFailedId: saveFailedId ?? this.saveFailedId,
    outcome: outcome ?? this.outcome,
    photoUrl: photoUrl != null ? photoUrl() : this.photoUrl,
    photoStatus: photoStatus ?? this.photoStatus,
    photoSoonId: photoSoonId ?? this.photoSoonId,
  );
}
