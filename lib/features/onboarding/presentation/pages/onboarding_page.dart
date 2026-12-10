import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/training.dart';
import '../../domain/usecases/watch_onboarding.dart';
import '../bloc/device_connect/device_connect_bloc.dart';
import '../bloc/training_wizard/training_wizard_bloc.dart';
import '../widgets/onboarding_texts.dart';
import '../widgets/wizard_about_you_step.dart';
import '../widgets/wizard_availability_step.dart';
import '../widgets/wizard_goal_step.dart';
import '../widgets/wizard_summary_step.dart';
import 'device_connect_page.dart';

/// Onboarding de entrada (antes de Inicio), en páginas a pantalla completa:
/// objetivo → cuéntanos de ti → disponibilidad → resumen → «Último paso ·
/// Conecta tu reloj o app».
///
/// Los pasos del asistente los lleva [TrainingWizardBloc] (un solo estado:
/// valida, vuelve sin perder respuestas y guarda el borrador para retomar).
/// «Saltar» guarda el borrador y va al último paso; ahí «Continuar» o
/// «Después» terminan la entrada y la redirección lleva a Inicio.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            sl<TrainingWizardBloc>()..add(const TrainingWizardStarted()),
      ),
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

  /// Se volvió a abrir la app con el plan ya creado: se retoma en el último
  /// paso y no hay asistente al que volver.
  late final bool _resumedWithPlan;
  late bool _onDevices;

  TrainingWizardBloc get _wizard => context.read<TrainingWizardBloc>();

  @override
  void initState() {
    super.initState();
    _resumedWithPlan = sl<WatchOnboarding>().current?.plan != null;
    _onDevices = _resumedWithPlan;
    _pages = PageController(initialPage: _indexOf(_wizard.state));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  int _indexOf(TrainingWizardState w) =>
      _onDevices ? w.visibleSteps.length : w.visibleSteps.indexOf(w.step);

  void _syncPage() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_pages.hasClients) return;
    final target = _indexOf(_wizard.state);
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

  void _goToDevices(bool value) {
    setState(() => _onDevices = value);
    _syncPage();
  }

  /// `null` si no se puede volver desde la página actual.
  VoidCallback? _backAction(TrainingWizardState w) {
    if (_onDevices) {
      return _resumedWithPlan && w.plan == null
          ? null
          : () => _goToDevices(false);
    }
    if (w.previousStep == null || w.isBusy) return null;
    return () => _wizard.add(const TrainingWizardBackPressed());
  }

  void _skip() {
    _wizard.add(const TrainingWizardClosed());
    _goToDevices(true);
  }

  void _next(TrainingWizardState w) => w.step == WizardStep.summary
      ? _goToDevices(true)
      : _wizard.add(const TrainingWizardNextPressed());

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final c = context.elsaColors;

    return BlocConsumer<TrainingWizardBloc, TrainingWizardState>(
      listenWhen: (a, b) => a.step != b.step,
      listener: (_, _) => _syncPage(),
      builder: (context, w) {
        final back = _backAction(w);
        final total = w.visibleSteps.length + 1;
        final index = _indexOf(w);

        return PopScope(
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
                        onSkip:
                            _onDevices ||
                                w.isBusy ||
                                w.step == WizardStep.summary
                            ? null
                            : _skip,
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
                              for (final step in w.visibleSteps)
                                _StepPage(
                                  key: ValueKey(step),
                                  step: step,
                                  current: step == w.step,
                                ),
                              const _Scrollable(child: DeviceConnectBody()),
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
                        child: _onDevices
                            ? DeviceConnectActions(
                                onFinish: () => context
                                    .read<DeviceConnectBloc>()
                                    .add(const DeviceEntryFinished()),
                              )
                            : ElsaButton(
                                label: w.step == WizardStep.availability
                                    ? s.save
                                    : s.continueLabel,
                                expand: true,
                                loading: w.isBusy,
                                onPressed: w.isBusy ? null : () => _next(w),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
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
  const _Scrollable({required this.child});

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
