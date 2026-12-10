import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/basic_profile.dart';
import '../bloc/basic_data/basic_data_bloc.dart';
import '../widgets/onboarding_texts.dart';
import '../widgets/weight_height_fields.dart';

/// Abre `ONB-010 · Puerta de datos básicos` (la abre «Completa tus datos»).
/// «Ahora no» o la X la cierran sin guardar.
Future<void> showBasicDataSheet(BuildContext context) => showElsaModal<void>(
  context: context,
  builder: (_) => BlocProvider(
    create: (_) => sl<BasicDataBloc>(),
    child: const BasicDataSheet(),
  ),
);

class BasicDataSheet extends StatefulWidget {
  const BasicDataSheet({super.key});

  @override
  State<BasicDataSheet> createState() => _BasicDataSheetState();
}

class _BasicDataSheetState extends State<BasicDataSheet> {
  // Se crean al montar: algunos campos no se muestran y un `late` perezoso
  // se crearía por primera vez en dispose().
  late final TextEditingController _birthDate;
  late final TextEditingController _weight;
  late final TextEditingController _height;

  @override
  void initState() {
    super.initState();
    final initial = context.read<BasicDataBloc>().state;
    _birthDate = TextEditingController(text: initial.birthDate);
    _weight = TextEditingController(text: initial.weight);
    _height = TextEditingController(text: initial.height);
  }

  @override
  void dispose() {
    _birthDate.dispose();
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final bloc = context.read<BasicDataBloc>();
    return BlocConsumer<BasicDataBloc, BasicDataState>(
      listenWhen: (a, b) => b.status == BasicDataStatus.saved,
      listener: (context, _) => Navigator.of(context).pop(),
      builder: (context, state) {
        final fields = <Widget>[
          if (state.shows(BasicField.birthDate))
            ElsaDateField(
              label: s.birthDateLabel,
              placeholder: s.birthDatePlaceholder,
              controller: _birthDate,
              errorText: s.onboardingError(state.errorOf(BasicField.birthDate)),
              onChanged: (v) => bloc.add(BasicDataBirthDateChanged(v)),
            ),
          if (state.shows(BasicField.sex))
            _Labeled(
              label: s.sexLabel,
              error: s.onboardingError(state.errorOf(BasicField.sex)),
              child: ElsaSegmented<Sex?>(
                options: s.sexOptions,
                selected: state.sex,
                semanticLabel: s.sexLabel,
                onChanged: (v) => bloc.add(BasicDataSexChanged(v!)),
              ),
            ),
          if (state.shows(BasicField.weight) || state.shows(BasicField.height))
            WeightHeightFields(
              weightController: _weight,
              heightController: _height,
              weightError: s.onboardingError(state.errorOf(BasicField.weight)),
              heightError: s.onboardingError(state.errorOf(BasicField.height)),
              onWeightChanged: (v) => bloc.add(BasicDataWeightChanged(v)),
              onHeightChanged: (v) => bloc.add(BasicDataHeightChanged(v)),
            ),
          if (state.shows(BasicField.level))
            _Labeled(
              label: s.levelLabel,
              error: s.onboardingError(state.errorOf(BasicField.level)),
              child: ElsaOptionGroup<SportLevel>(
                options: s.levelOptions,
                selected: state.level,
                semanticLabel: s.levelLabel,
                onChanged: (v) => bloc.add(BasicDataLevelChanged(v)),
              ),
            ),
        ];
        return ElsaModal(
          overline: s.basicDataOverline,
          title: s.basicDataTitle,
          message: s.basicDataMessage,
          closeLabel: s.close,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < fields.length; i++) ...[
                if (i > 0) const SizedBox(height: ElsaSpace.space4),
                fields[i],
              ],
              if (state.failure != null) ...[
                const SizedBox(height: ElsaSpace.space6),
                ElsaNotice(
                  kind: ElsaNoticeKind.danger,
                  message: s.onboardingFailure(state.failure!),
                ),
              ],
            ],
          ),
          actions: [
            ElsaButton(
              label: s.basicDataSave,
              expand: true,
              loading: state.isSaving,
              onPressed: state.isSaving
                  ? null
                  : () => bloc.add(const BasicDataSubmitted()),
            ),
            ElsaButton(
              label: s.notNow,
              variant: ElsaButtonVariant.outlineNeutral,
              expand: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }
}

/// Label de campo sobre un grupo de opciones (8 de separación) y, si hay,
/// el error debajo.
class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.child, this.error});

  final String label;
  final Widget child;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElsaFieldLabel(label, error: error != null),
        const SizedBox(height: ElsaSpace.space2),
        child,
        if (error != null) ...[
          const SizedBox(height: ElsaSpace.space2),
          Text(
            error!,
            style: context.elsaText.bodySm.copyWith(color: c.statusDangerFg),
          ),
        ],
      ],
    );
  }
}
