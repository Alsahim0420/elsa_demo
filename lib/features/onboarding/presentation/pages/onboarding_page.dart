import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/getting_started.dart';
import '../../domain/entities/training.dart';
import '../bloc/basic_data/basic_data_bloc.dart';
import '../bloc/device_connect/device_connect_bloc.dart';
import '../bloc/onboarding_flow/onboarding_flow_bloc.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';
import '../widgets/onboarding_texts.dart';
import '../widgets/wizard_about_you_step.dart';
import '../widgets/wizard_availability_step.dart';
import '../widgets/wizard_goal_step.dart';
import '../widgets/wizard_summary_step.dart';
import 'basic_data_sheet.dart';
import 'device_connect_page.dart';

/// Primeros pasos al abrir la app (antes de Inicio), en páginas a pantalla
/// completa. Se abre cada vez que la persona entra o abre la app con sesión
/// y queda algún paso con pantalla sin hacer; solo muestra esos pasos, en
/// este orden y cada uno en su página:
///
/// 1. «Define tus objetivos»: el asistente, una página por paso (objetivo →
///    cuéntanos de ti → disponibilidad → resumen).
/// 2. «Completa tus datos»: solo los datos básicos que falten.
/// 3. «Último paso · Conecta tu reloj o app».
///
/// [OnboardingFlowBloc] lleva el paso actual y el cierre; el asistente lo
/// lleva [TrainingWizardBloc] (valida, vuelve sin perder respuestas y guarda
/// el borrador). «Saltar» pasa al siguiente paso; al terminar o saltar el
/// último, la redirección lleva a Inicio.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => sl<OnboardingFlowBloc>()),
      BlocProvider(
        create: (_) =>
            sl<TrainingWizardBloc>()..add(const TrainingWizardStarted()),
      ),
      // Perezoso: se crea al llegar a su página, con lo que ya se respondió
      // en «Cuéntanos de ti», para pedir solo lo que siga faltando.
      BlocProvider(create: (_) => sl<BasicDataBloc>()),
      BlocProvider(create: (_) => sl<DeviceConnectBloc>()),
    ],
    child: const _OnboardingView(),
  );
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  late final PageController _pages;

  OnboardingFlowBloc get _flow => context.read<OnboardingFlowBloc>();
  TrainingWizardBloc get _wizard => context.read<TrainingWizardBloc>();

  /// El asistente forma parte de las páginas (aún no hay plan).
  late final bool _hasWizard = _flow.state.steps.contains(
    GettingStartedStep.seasonGoals,
  );

  @override
  void initState() {
    super.initState();
    _pages = PageController(initialPage: _pageIndex());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Páginas que ocupa [step]: el asistente, una por paso visible.
  int _pageCount(GettingStartedStep step) =>
      step == GettingStartedStep.seasonGoals
      ? _wizard.state.visibleSteps.length
      : 1;

  int _pageIndex() {
    final flow = _flow.state;
    var index = 0;
    for (var i = 0; i < flow.index; i++) {
      index += _pageCount(flow.steps[i]);
    }
    if (flow.step == GettingStartedStep.seasonGoals) {
      index += _wizard.state.pageIndex;
    }
    return index;
  }

  void _syncPage() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_pages.hasClients) return;
    final target = _pageIndex();
    if (_pages.page?.round() == target) return;
    if (ElsaMotion.reduce(context)) {
      _pages.jumpToPage(target);
    } else {
      _pages.animateToPage(
        target,
        duration: ElsaMotion.normal,
        curve: ElsaMotion.standard,
      );
    }
  });

  void _nextStep() => _flow.add(const OnboardingFlowNextPressed());

  /// `null` si no se puede volver desde la página actual.
  VoidCallback? _backAction(
    OnboardingFlowState flow,
    TrainingWizardState? wizard,
  ) {
    if (flow.isBusy) return null;
    if (flow.step == GettingStartedStep.seasonGoals) {
      if (wizard!.isBusy) return null;
      if (wizard.previousStep != null) {
        return () => _wizard.add(const TrainingWizardBackPressed());
      }
    }
    return flow.isFirst
        ? null
        : () => _flow.add(const OnboardingFlowBackPressed());
  }

  /// «Saltar»: pasa al siguiente paso. No sale en el resumen del plan ni en
  /// dispositivos (que tiene «Después»).
  VoidCallback? _skipAction(
    OnboardingFlowState flow,
    TrainingWizardState? wizard,
  ) {
    if (flow.isBusy) return null;
    return switch (flow.step) {
      GettingStartedStep.seasonGoals =>
        wizard!.isBusy || wizard.step == WizardStep.summary
            ? null
            : () {
                _wizard.add(const TrainingWizardClosed());
                _nextStep();
              },
      GettingStartedStep.completeProfile => () {
        if (!context.read<BasicDataBloc>().state.isSaving) _nextStep();
      },
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;
    final flow = context.watch<OnboardingFlowBloc>().state;
    final wizard = _hasWizard
        ? context.watch<TrainingWizardBloc>().state
        : null;
    final back = _backAction(flow, wizard);
    final total = flow.steps.fold(0, (n, step) => n + _pageCount(step));
    final index = _pageIndex();

    return MultiBlocListener(
      listeners: [
        BlocListener<OnboardingFlowBloc, OnboardingFlowState>(
          listenWhen: (a, b) => a.index != b.index,
          listener: (_, _) => _syncPage(),
        ),
        if (_hasWizard)
          BlocListener<TrainingWizardBloc, TrainingWizardState>(
            listenWhen: (a, b) => a.step != b.step,
            listener: (_, _) => _syncPage(),
          ),
      ],
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) back?.call();
        },
        child: Scaffold(
          backgroundColor: c.bgCanvas,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: ElsaSize.formMaxWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(
                      onBack: back,
                      onSkip: _skipAction(flow, wizard),
                      count: total,
                      index: index,
                    ),
                    Expanded(
                      child: Semantics(
                        label: s.wizardStepOf(index + 1, total),
                        child: PageView(
                          controller: _pages,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (final step in flow.steps)
                              ...switch (step) {
                                GettingStartedStep.seasonGoals => [
                                  for (final w in wizard!.visibleSteps)
                                    _StepPage(
                                      key: ValueKey(w),
                                      step: w,
                                      current:
                                          flow.step == step && w == wizard.step,
                                    ),
                                ],
                                GettingStartedStep.completeProfile => [
                                  const _Scrollable(
                                    key: ValueKey(
                                      GettingStartedStep.completeProfile,
                                    ),
                                    child: _ProfileStep(),
                                  ),
                                ],
                                _ => [
                                  const _Scrollable(
                                    key: ValueKey(
                                      GettingStartedStep.syncDevices,
                                    ),
                                    child: DeviceConnectBody(),
                                  ),
                                ],
                              },
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ElsaSpace.space4,
                        0,
                        ElsaSpace.space4,
                        ElsaSpace.space6,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (flow.failure != null) ...[
                            ElsaNotice(
                              kind: ElsaNoticeKind.danger,
                              message: s.onboardingFailure(flow.failure!),
                            ),
                            const SizedBox(height: ElsaSpace.space4),
                          ],
                          switch (flow.step) {
                            GettingStartedStep.seasonGoals => _WizardActions(
                              wizard: wizard!,
                              finishing: flow.isBusy,
                              onNext: wizard.step == WizardStep.summary
                                  ? _nextStep
                                  : () => _wizard.add(
                                      const TrainingWizardNextPressed(),
                                    ),
                            ),
                            GettingStartedStep.completeProfile =>
                              _ProfileActions(finishing: flow.isBusy),
                            _ => DeviceConnectActions(
                              onFinish: _nextStep,
                              saving: flow.isBusy,
                            ),
                          },
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «Continuar» del asistente («Guardar» en disponibilidad).
class _WizardActions extends StatelessWidget {
  const _WizardActions({
    required this.wizard,
    required this.finishing,
    required this.onNext,
  });

  final TrainingWizardState wizard;
  final bool finishing;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final busy = wizard.isBusy || finishing;
    return ElsaButton(
      label: wizard.step == WizardStep.availability ? s.save : s.continueLabel,
      expand: true,
      loading: busy,
      onPressed: busy ? null : onNext,
    );
  }
}

/// Página «Completa tus datos»: los datos básicos que falten. Al guardar
/// pasa al siguiente paso.
class _ProfileStep extends StatelessWidget {
  const _ProfileStep();

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final c = context.elsaColors;
    return BlocListener<BasicDataBloc, BasicDataState>(
      listenWhen: (a, b) =>
          a.status != b.status && b.status == BasicDataStatus.saved,
      listener: (context, _) => context.read<OnboardingFlowBloc>().add(
        const OnboardingFlowNextPressed(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.basicDataOverline.toUpperCase(),
            style: t.labelCaps.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space2),
          Semantics(
            header: true,
            child: Text(s.stepCompleteProfile, style: t.titleSection),
          ),
          const SizedBox(height: ElsaSpace.space2),
          Text(
            s.basicDataMessage,
            style: t.bodySm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: ElsaSpace.space6),
          const BasicDataForm(),
        ],
      ),
    );
  }
}

/// «Guardar y continuar» de «Completa tus datos».
class _ProfileActions extends StatelessWidget {
  const _ProfileActions({required this.finishing});

  final bool finishing;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final saving = context.select((BasicDataBloc b) => b.state.isSaving);
    final busy = saving || finishing;
    return ElsaButton(
      label: s.basicDataSave,
      expand: true,
      loading: busy,
      onPressed: busy
          ? null
          : () => context.read<BasicDataBloc>().add(const BasicDataSubmitted()),
    );
  }
}

/// Volver, indicador de página y «Saltar».
class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.onSkip,
    required this.count,
    required this.index,
  });

  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ElsaSpace.space2,
        ElsaSpace.space2,
        ElsaSpace.space4,
        0,
      ),
      child: SizedBox(
        height: ElsaSize.touch,
        child: Row(
          children: [
            if (onBack != null)
              ElsaIconButton(
                icon: ElsaIcons.caretLeft,
                semanticLabel: s.previousStep,
                onPressed: onBack,
              )
            else
              const SizedBox(width: ElsaSize.touch),
            const SizedBox(width: ElsaSpace.space2),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ElsaPageIndicator(count: count, index: index),
              ),
            ),
            if (onSkip != null)
              ElsaTextLink(label: s.onboardingSkip, onPressed: onSkip),
          ],
        ),
      ),
    );
  }
}

/// Un paso del asistente: título, contenido y, en el paso actual, el aviso
/// de error si lo hay.
class _StepPage extends StatelessWidget {
  const _StepPage({super.key, required this.step, required this.current});

  final WizardStep step;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final t = context.elsaText;
    final failure = current
        ? context.select((TrainingWizardBloc b) => b.state.failure)
        : null;
    return _Scrollable(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(s.wizardTitle(step), style: t.titleSection),
          ),
          const SizedBox(height: ElsaSpace.space6),
          switch (step) {
            WizardStep.goal => const WizardGoalStep(),
            WizardStep.aboutYou => const WizardAboutYouStep(),
            WizardStep.availability => const WizardAvailabilityStep(),
            WizardStep.summary => const WizardSummaryStep(),
          },
          if (failure != null) ...[
            const SizedBox(height: ElsaSpace.space6),
            ElsaNotice(
              kind: ElsaNoticeKind.danger,
              message: s.onboardingFailure(failure),
            ),
          ],
        ],
      ),
    );
  }
}

class _Scrollable extends StatelessWidget {
  const _Scrollable({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      ElsaSpace.space4,
      ElsaSpace.space6,
      ElsaSpace.space4,
      ElsaSpace.space6,
    ),
    child: child,
  );
}
