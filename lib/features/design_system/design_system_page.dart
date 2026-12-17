import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/widgets.dart';

/// Galería del sistema de diseño: todos los componentes de Penpot en
/// funcionamiento, para revisarlos en ambos temas.
class DesignSystemPage extends StatefulWidget {
  const DesignSystemPage({super.key, required this.onToggleTheme});

  final VoidCallback onToggleTheme;

  @override
  State<DesignSystemPage> createState() => _DesignSystemPageState();
}

class _DesignSystemPageState extends State<DesignSystemPage> {
  int _tab = 0;
  bool _terms = false;
  bool _garmin = true;
  bool _wahoo = false;
  String _chip = 'Ruta';
  String _period = 'semana';
  int _plan = 1;
  int _page = 0;
  bool _option = true;
  bool _gettingStarted = true;
  int _section = 0;
  int _proPlan = 3;
  bool _liked = false;
  bool _following = false;
  int _card = 0;
  int? _openWeek = 1;
  int _weekOffset = 0;
  double? _weight;
  DateTime? _birth;
  String? _document = 'Cédula de ciudadanía';
  final _startTime = TextEditingController();
  int? _coachStyle;
  bool _coachReplying = false;
  final _coachInput = TextEditingController();

  @override
  void dispose() {
    _startTime.dispose();
    _coachInput.dispose();
    super.dispose();
  }

  static const _destinations = [
    ElsaNavDestination(label: 'Inicio', icon: ElsaIcons.house),
    ElsaNavDestination(label: 'Entreno', icon: ElsaIcons.personSimpleBike),
    ElsaNavDestination(label: 'Coach', icon: ElsaIcons.chatCircleDots),
    ElsaNavDestination(label: 'Comunidad', icon: ElsaIcons.usersThree),
    ElsaNavDestination(label: 'Perfil', iconBuilder: _profileIcon),
  ];

  void _update(VoidCallback fn) => setState(fn);

  static Widget _profileIcon(BuildContext context, bool selected) =>
      const ElsaAvatar(name: 'Ana');

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= ElsaBreakpoint.lg;
    final content = _Gallery(state: this);

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            ElsaSideNav(
              destinations: _destinations,
              selectedIndex: _tab,
              onSelected: (i) => setState(() => _tab = i),
            ),
            Expanded(
              child: Column(
                children: [
                  ElsaAppBar(
                    trailing: ElsaThemeToggle(onPressed: widget.onToggleTheme),
                  ),
                  Expanded(child: content),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: ElsaAppBar(
        trailing: ElsaThemeToggle(onPressed: widget.onToggleTheme),
      ),
      body: content,
      bottomNavigationBar: ElsaBottomNav(
        destinations: _destinations,
        selectedIndex: _tab,
        onSelected: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.state});

  final _DesignSystemPageState state;

  void _set(VoidCallback fn) => state._update(fn);

  @override
  Widget build(BuildContext context) {
    final t = context.elsaText;
    final s = state;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space6),
      children: [
        _Section(
          title: 'Tipografía',
          children: [
            Text('ELSA 360'.toUpperCase(), style: t.displayLg),
            Text('Título de pantalla'.toUpperCase(), style: t.titleScreen),
            Text('Título de sección', style: t.titleSection),
            Text('Título de elemento', style: t.titleMd),
            Text('Texto pequeño para el cuerpo.', style: t.bodySm),
            Text('Etiqueta en mayúsculas'.toUpperCase(), style: t.labelCaps),
          ],
        ),
        _Section(
          title: 'Botón',
          children: [
            ElsaButton(label: 'Continuar', onPressed: () {}, expand: true),
            Wrap(
              spacing: ElsaSpace.space2,
              runSpacing: ElsaSpace.space2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.primaryMd,
                ),
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.primarySm,
                ),
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.secondary,
                ),
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.outlineBrand,
                ),
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.outlineNeutral,
                ),
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.outlineNeutralMd,
                ),
                ElsaButton(
                  label: 'Continuar',
                  onPressed: () {},
                  variant: ElsaButtonVariant.text,
                ),
                ElsaIconCircleButton(
                  icon: ElsaIcons.plus,
                  onPressed: () {},
                  semanticLabel: 'Añadir',
                ),
                ElsaLinkArrow(label: 'Ver plan', onPressed: () {}),
                ElsaIconButton(
                  icon: ElsaIcons.bell,
                  onPressed: () {},
                  semanticLabel: 'Notificaciones',
                ),
              ],
            ),
            const ElsaButton(
              label: 'Deshabilitado',
              onPressed: null,
              expand: true,
            ),
            ElsaButton(
              label: 'Guardando',
              onPressed: () {},
              loading: true,
              expand: true,
            ),
            ElsaProviderButton(
              provider: ElsaBrandMark.google,
              onPressed: () {},
            ),
            ElsaProviderButton(provider: ElsaBrandMark.apple, onPressed: () {}),
          ],
        ),
        _Section(
          title: 'Campo de texto',
          children: [
            const ElsaTextField(label: 'Correo', placeholder: 'tu@correo.com'),
            const ElsaTextField(
              label: 'Correo',
              placeholder: 'tu@correo.com',
              errorText: 'Revisa el correo: falta el dominio.',
            ),
            const ElsaTextField.password(),
            const ElsaTextField.search(placeholder: 'Buscar retos'),
            const ElsaTextField(
              label: 'Correo',
              placeholder: 'tu@correo.com',
              enabled: false,
            ),
          ],
        ),
        _Section(
          title: 'Selector con regla (propuesto)',
          children: [
            ElsaRulerPicker(
              label: 'Peso actual (kg)',
              unit: 'kg',
              value: s._weight,
              min: 30,
              max: 250,
              initialValue: 70,
              step: 0.5,
              decimals: 1,
              hint: 'Desliza la regla o usa − y +',
              decreaseLabel: 'Restar',
              increaseLabel: 'Sumar',
              onChanged: (v) => _set(() => s._weight = v),
            ),
            ElsaRulerPicker(
              label: 'Estatura (cm)',
              unit: 'cm',
              value: 172,
              min: 120,
              max: 230,
              initialValue: 170,
              errorText: 'Revisa la estatura.',
              decreaseLabel: 'Restar',
              increaseLabel: 'Sumar',
              onChanged: (_) {},
            ),
          ],
        ),
        _Section(
          title: 'Selector de fecha con ruedas (propuesto)',
          children: [
            ElsaWheelDatePicker(
              label: 'Fecha de nacimiento',
              value: s._birth,
              firstDate: DateTime(1926),
              lastDate: DateTime(2010, 12, 31),
              initialDate: DateTime(1996),
              monthLabels: const [
                'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', //
                'Jul', 'Ago', 'Sept', 'Oct', 'Nov', 'Dic',
              ],
              describe: (d) => '${d.day}/${d.month}/${d.year}',
              caption: (d) => '${2026 - d.year} años',
              hint: 'Gira las ruedas para elegir',
              dayLabel: 'Día',
              monthLabel: 'Mes',
              yearLabel: 'Año',
              onChanged: (d) => _set(() => s._birth = d),
            ),
          ],
        ),
        _Section(
          title: 'Objetivos y plan (SD 11.18, SD 11.30 y propuestos)',
          children: [
            const ElsaToast(
              message: 'Sesión marcada como hecha',
              actionLabel: 'Deshacer · 72h',
              onAction: _noop,
            ),
            ElsaButton(
              label: 'Ver aviso con acción',
              variant: ElsaButtonVariant.outlineNeutralMd,
              onPressed: () => showElsaToast(
                context,
                message: 'Sesión marcada como hecha',
                actionLabel: 'Deshacer · 72h',
                onAction: () {},
              ),
            ),
            const ElsaSessionProfile(
              label: 'Calentamiento',
              caption: '10 min en zona 1',
            ),
            const ElsaElevationProfile(
              points: [
                Offset(0, 1480),
                Offset(8, 1560),
                Offset(15, 1510),
                Offset(24, 1640),
                Offset(33, 1530),
                Offset(42.2, 1490),
              ],
              semanticLabel: 'Perfil de la ruta: 42,2 km · 480 m D+',
              startLabel: '0 km',
              endLabel: '42,2 km',
            ),
            ElsaTimeField(
              label: 'Hora de largada',
              controller: s._startTime,
              onChanged: (_) {},
            ),
          ],
        ),
        _Section(
          title: 'Inicio (SD 11.7, INI-004 y propuestos)',
          padded: false,
          children: [
            const ElsaAppTopBar(
              actions: [
                Flexible(child: ElsaPlanChip(label: '5 días Pro')),
                SizedBox(width: ElsaSpace.space1_5),
                ElsaNotificationBell(
                  count: 3,
                  semanticLabel: 'Notificaciones, 3 sin leer',
                ),
                ElsaNotificationBell(
                  count: 12,
                  semanticLabel: 'Notificaciones, 12 sin leer',
                ),
                ElsaAvatar(name: 'Laura'),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElsaContextMenu<int>(
                    items: const [
                      ElsaContextMenuItem(value: 0, label: 'Mi Perfil'),
                      ElsaContextMenuItem(value: 1, label: 'Configuración'),
                      ElsaContextMenuItem(value: 2, label: 'Cerrar sesión'),
                    ],
                    onSelected: (_) {},
                  ),
                  const SizedBox(height: ElsaSpace.space3),
                  ElsaMediaRow(
                    title: 'Gran Fondo Medellín',
                    body: 'Próximo evento con tu comunidad · en 12 días',
                    onTap: () {},
                  ),
                  const SizedBox(height: ElsaSpace.space3),
                  ElsaMediaRow(
                    title: 'Z2 suave 45 min',
                    body: 'vie 4 dic',
                    thumbnail: false,
                    onTap: () {},
                  ),
                  const SizedBox(height: ElsaSpace.space3),
                  SizedBox(
                    height: 120,
                    child: ElsaRefresh(
                      onRefresh: () =>
                          Future<void>.delayed(const Duration(seconds: 1)),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          ElsaCard(child: Text('Desliza hacia abajo')),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        _Section(
          title: 'Entreno (SD 11.18 y propuestos)',
          padded: false,
          children: [
            ElsaChipTabs<int>(
              semanticLabel: 'Secciones de Entreno',
              selected: s._section,
              onChanged: (i) => _set(() => s._section = i),
              options: const {
                0: 'Hoy',
                1: 'Semana',
                2: 'Histórico',
                3: 'Nutrición',
                4: 'Bienestar',
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElsaCarousel(
                    semanticLabel: 'Tu estado de hoy',
                    index: s._card,
                    onChanged: (i) => _set(() => s._card = i),
                    pages: const [
                      ElsaCard(
                        padding: EdgeInsets.all(ElsaSpace.space4),
                        child: ElsaReadinessScale(
                          labels: [
                            'Recuperando',
                            'Óptimo',
                            'Productivo',
                            'Entrenando fuerte',
                          ],
                          index: 1,
                        ),
                      ),
                      ElsaCard(
                        padding: EdgeInsets.all(ElsaSpace.space4),
                        child: Text(
                          'Ayer cerraste con buena carga. Hoy toca un rodaje '
                          'suave en zona 2 para recuperar.',
                        ),
                      ),
                      ElsaCard(
                        padding: EdgeInsets.all(ElsaSpace.space4),
                        child: Text('Recuperación'),
                      ),
                    ],
                  ),
                  const SizedBox(height: ElsaSpace.space4),
                  ElsaLoadCalendar(
                    expandedIndex: s._openWeek,
                    onToggle: (i) =>
                        _set(() => s._openWeek = s._openWeek == i ? null : i),
                    weeks: const [
                      ElsaLoadWeek(
                        label: '16 nov a 22 nov',
                        value: '5h 20m · 340 TSS',
                        days: [
                          ElsaLoadDay(
                            label: 'Lun 16',
                            value: 'Rodaje Z2 · 1h 30m',
                          ),
                        ],
                      ),
                      ElsaLoadWeek(
                        label: '23 nov a 29 nov · abierta',
                        value: '2h 05m / 4h 30m',
                        current: true,
                        days: [
                          ElsaLoadDay(
                            label: 'Lun 23',
                            value: 'Rodaje Z2 · 1h 30m',
                          ),
                          ElsaLoadDay(label: 'Mar 24', value: 'Sin sesiones'),
                        ],
                      ),
                      ElsaLoadWeek(
                        label: '30 nov a 6 dic',
                        value: '6h 30m planificadas',
                      ),
                    ],
                  ),
                  const SizedBox(height: ElsaSpace.space4),
                  ElsaWeekSwitcher(
                    label: s._weekOffset == 0
                        ? '23 nov a 29 nov'
                        : 'Semana ${s._weekOffset}',
                    previousLabel: 'Semana anterior',
                    nextLabel: 'Semana siguiente',
                    onPrevious: s._weekOffset > -4
                        ? () => _set(() => s._weekOffset--)
                        : null,
                    onNext: () => _set(() => s._weekOffset++),
                  ),
                  const SizedBox(height: ElsaSpace.space3),
                  const ElsaTrackColumns(
                    semanticLabel: 'Realizado 2h 05m de 4h 30m planificado.',
                    doneLabel: 'Realizado',
                    plannedLabel: 'Planificado',
                    missedLabel: 'No realizado',
                    days: [
                      ElsaTrackDay(label: 'L', done: 45),
                      ElsaTrackDay(label: 'M'),
                      ElsaTrackDay(label: 'X', missed: 90),
                      ElsaTrackDay(label: 'J', planned: 60, highlighted: true),
                      ElsaTrackDay(label: 'V', planned: 40),
                      ElsaTrackDay(label: 'S'),
                      ElsaTrackDay(label: 'D', planned: 120),
                    ],
                  ),
                  const SizedBox(height: ElsaSpace.space4),
                  ElsaLineChart(
                    semanticLabel: 'Gestión del rendimiento: 15 días.',
                    zeroLine: true,
                    firstLabel: '26 nov',
                    lastLabel: '10 dic',
                    series: [
                      ElsaLineSeries(
                        label: 'Fitness',
                        values: const [52, 53, 53, 54, 55, 55, 56],
                        color: context.elsaColors.statusInfoFg,
                      ),
                      ElsaLineSeries(
                        label: 'Fatiga',
                        values: const [48, 55, 60, 52, 58, 62, 57],
                        color: context.elsaColors.dataHeartRate,
                      ),
                      ElsaLineSeries(
                        label: 'Forma',
                        values: const [4, -2, -7, 2, -3, -7, -1],
                        color: context.elsaColors.dataPrimary,
                      ),
                      ElsaLineSeries(
                        label: 'ACWR',
                        values: const [0.5, 0.6, 0.7, 0.62, 0.66, 0.7, 0.59],
                        color: context.elsaColors.dataPower,
                        secondary: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: ElsaSpace.space4),
                  Builder(
                    builder: (anchor) => ElsaButton(
                      label: 'Aviso de la gráfica',
                      variant: ElsaButtonVariant.outlineBrand,
                      onPressed: () => showElsaChartNotice(
                        context: context,
                        anchor: anchor,
                        title: 'Zonas Coggan 7',
                        message: 'Sin datos suficientes para este periodo',
                      ),
                    ),
                  ),
                  const SizedBox(height: ElsaSpace.space3),
                  const ElsaChartNotice(
                    title: 'Zonas Coggan 7',
                    message: 'Sin datos suficientes para este periodo',
                  ),
                ],
              ),
            ),
          ],
        ),
        _Section(
          title: 'Checkbox · Switch · Chip · Badge · Segmented',
          children: [
            ElsaCheckbox(
              value: s._terms,
              label: 'Acepto los términos',
              onChanged: (v) => _set(() => s._terms = v),
            ),
            const ElsaCheckbox(
              value: false,
              label: 'Acepto los términos',
              hasError: true,
              onChanged: null,
            ),
            ElsaSwitch(
              label: 'Garmin',
              value: s._garmin,
              onChanged: (v) => _set(() => s._garmin = v),
            ),
            Wrap(
              spacing: ElsaSpace.space2,
              children: [
                for (final c in ['Ruta', 'Rodillo', 'MTB'])
                  ElsaChip(
                    label: c,
                    selected: s._chip == c,
                    onSelected: (_) => _set(() => s._chip = c),
                  ),
              ],
            ),
            const Wrap(
              spacing: ElsaSpace.space2,
              runSpacing: ElsaSpace.space2,
              children: [
                ElsaBadge(label: 'Óptimo', status: ElsaStatus.success),
                ElsaBadge(label: 'Atención', status: ElsaStatus.warning),
                ElsaBadge(label: 'Exceso', status: ElsaStatus.danger),
                ElsaBadge(label: 'Info', status: ElsaStatus.info),
              ],
            ),
            ElsaSegmented<String>(
              semanticLabel: 'Periodo',
              options: const {'semana': 'Semana', 'mes': 'Mes', 'anio': 'Año'},
              selected: s._period,
              onChanged: (v) => _set(() => s._period = v),
            ),
          ],
        ),
        _Section(
          title: 'Cards',
          children: [
            ElsaInfoCard(
              title: 'Conecta tu Garmin',
              body: 'Sincroniza tus salidas automáticamente.',
              actionLabel: 'Conectar',
              onAction: () {},
            ),
            ElsaCtaCard(
              title: 'Pásate a ELSA Pro',
              body: 'Planes ilimitados y coach sin límite.',
              actionLabel: 'Quiero ser Pro',
              onAction: () {},
            ),
            ElsaSelectableCard(
              title: 'Título de la opción',
              body: 'Texto de la opción.',
              selected: s._option,
              onTap: () => _set(() => s._option = !s._option),
            ),
            const ElsaComparisonCard(
              title: 'Planes de entreno',
              items: [
                ElsaBenefit(
                  title: 'Freemium',
                  description: 'Un plan a la vez.',
                  included: false,
                ),
                ElsaBenefit(
                  title: 'ELSA Pro',
                  description: 'Planes ilimitados.',
                ),
              ],
            ),
            ElsaGettingStartedCard(
              expanded: s._gettingStarted,
              onToggleExpanded: () =>
                  _set(() => s._gettingStarted = !s._gettingStarted),
              onHide: () {},
              steps: [
                ElsaGettingStartedStep(
                  label: 'Completa tus datos',
                  done: true,
                  onTap: () {},
                ),
                ElsaGettingStartedStep(
                  label: 'Sincroniza tus dispositivos',
                  onTap: () {},
                ),
                ElsaGettingStartedStep(
                  label: 'Define tus objetivos de temporada',
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Pagos (PAG-002, PAG-010 y propuestos)',
          children: [
            const ElsaTierComparison(
              title: 'Compara los planes',
              freeLabel: 'Freemium',
              proLabel: 'Pro',
              rows: [
                ElsaTierRow(
                  title: 'Planes de entreno',
                  free: 'Uno a la vez',
                  pro: 'Ilimitados',
                ),
                ElsaTierRow(
                  title: 'Coach nutricional',
                  free: 'No incluido',
                  pro: 'Incluido',
                  freeNote: 'Gratis los 2 primeros meses',
                ),
              ],
            ),
            ElsaPlanGrid(
              semanticLabel: 'Plan Pro',
              selectedIndex: s._proPlan,
              onSelected: (i) => _set(() => s._proPlan = i),
              options: const [
                ElsaPlanOption(
                  name: 'Mensual',
                  price: r'$ 49.000',
                  detail: 'Cada 30 días',
                ),
                ElsaPlanOption(
                  name: 'Trimestral',
                  price: r'$ 129.000',
                  detail: r'$ 43.000 al mes',
                ),
                ElsaPlanOption(
                  name: 'Semestral',
                  price: r'$ 239.000',
                  detail: r'$ 39.800 al mes',
                ),
                ElsaPlanOption(
                  name: 'Anual',
                  price: r'$ 399.000',
                  detail: r'$ 33.250 al mes',
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Club ELSA (CLB-011 a CLB-022 y propuestos)',
          children: [
            const ElsaPointsBalanceCard(
              label: 'Puntos para gastar',
              points: '8.500',
              unit: 'puntos',
              equivalent: r'Equivalen a $ 85.000',
            ),
            const ElsaLevelProgress(
              level: 'Nivel 2',
              points: '1.500 puntos de nivel',
              value: 0.06,
              badge: 'Pro',
              message: 'Te faltan 8.500 puntos para el nivel 3.',
            ),
            const ElsaExpiringLotNotice(
              message: '150 puntos vencen en 7 días. Úsalos en la tienda.',
            ),
            const ElsaPointsMovementRow(
              title: 'Reto Correr 100 km',
              detail: '8 dic 2026 · Ganados',
              points: '+450',
              positive: true,
            ),
            const ElsaPointsMovementRow(
              title: 'Pedido en IB Sports',
              detail: '3 dic 2026 · Canjeados',
              points: '-900',
              positive: false,
            ),
            const ElsaBrandBalanceRow(
              brand: 'IB Sports',
              points: '450 puntos',
              detail: 'Vence el 6 dic 2027',
            ),
            const ElsaBenefitRow(
              icon: ElsaIcons.bicycle,
              title: 'Una salida gratis cada 3 meses',
              status: 'Reclamar',
            ),
            const ElsaBenefitRow(
              icon: ElsaIcons.ticket,
              title: r'Bono de carrera de $ 100.000 cada 6 meses',
              status: 'Solo para Pro',
              statusKind: ElsaStatus.info,
              locked: true,
            ),
            ElsaProductCard(
              name: 'Jersey ELSA 2026',
              caption: 'Jersey',
              onTap: () {},
              price: const ElsaPointsPrice(
                price: r'$ 170.100',
                listPrice: r'$ 189.000',
                discount: '-10 %',
                points: 'Hasta 6.804 puntos',
              ),
            ),
            const ElsaCartSummary(
              lines: [
                ElsaSummaryLine('Subtotal', r'$ 170.100'),
                ElsaSummaryLine(
                  'Puntos usados (6.804)',
                  r'- $ 68.040',
                  highlight: true,
                ),
              ],
              totalLabel: 'Total a pagar',
              total: r'$ 102.060',
              note: 'Tope en esta compra: 6.804 puntos',
            ),
            const ElsaOrderStatus(
              label: 'En camino',
              status: ElsaStatus.success,
              steps: [
                ElsaOrderStep(title: 'Pagado', date: '13 dic', done: true),
                ElsaOrderStep(title: 'Enviado', date: '15 dic', done: true),
                ElsaOrderStep(title: 'Entregado'),
              ],
            ),
            const ElsaCouponCode(
              code: 'ELSA-GFNQ-7K4P2',
              caption: 'Válido hasta el 16 jun 2027',
            ),
            ElsaReferralCard(
              title: 'Gana puntos con tus amigos',
              link: 'elsa360.com/r/LAURA7Q',
              rewards: const [('Plan mensual', '+10'), ('Plan anual', '+100')],
              actionLabel: 'Compartir enlace',
              onShare: () {},
              copyLabel: 'Copiar',
              onCopy: () {},
            ),
          ],
        ),
        _Section(
          title: 'Listas',
          children: [
            ElsaListGroup(
              title: 'Datos del perfil',
              rows: [
                ElsaListRow(label: 'Peso', value: '68 kg', onTap: () {}),
                ElsaListRow(label: 'FTP', value: '245 W', onTap: () {}),
                ElsaListRow(label: 'Altura', value: '1,74 m', onTap: () {}),
              ],
            ),
            ElsaMediaListItem(
              title: 'Gran Fondo Bogotá',
              date: '7 dic 2026',
              onTap: () {},
            ),
            ElsaMediaListItem(
              title: 'Rodada larga',
              date: '10 nov 2026',
              metric: const ElsaMetric(label: 'Distancia', value: '40,5 km'),
              onTap: () {},
            ),
            ElsaDeviceRow(
              name: 'Garmin',
              connected: s._garmin,
              onChanged: (v) => _set(() => s._garmin = v),
            ),
            ElsaDeviceRow(
              name: 'Wahoo',
              connected: s._wahoo,
              onChanged: (v) => _set(() => s._wahoo = v),
            ),
          ],
        ),
        _Section(
          title: 'Avisos y métricas',
          children: [
            const ElsaNotice(
              message: 'Plan sincronizado.',
              kind: ElsaNoticeKind.success,
            ),
            const ElsaNotice(
              message: 'Tu carga está alta esta semana.',
              kind: ElsaNoticeKind.warning,
            ),
            const ElsaNotice(
              message: 'No pudimos guardar el entreno.',
              kind: ElsaNoticeKind.danger,
            ),
            const ElsaNotice(
              message: 'Nueva versión disponible.',
              kind: ElsaNoticeKind.info,
            ),
            const ElsaNotice(
              message: 'Muy pronto: planes de nutrición.',
              kind: ElsaNoticeKind.comingSoon,
            ),
            ElsaMetricGroup(
              metrics: [
                ElsaMetric(
                  label: 'Distancia',
                  value: '24,5 km',
                  tone: ElsaMetricTone.brand,
                  onInfo: () {},
                ),
                ElsaMetric(
                  label: 'Carga',
                  value: '80/100',
                  tone: ElsaMetricTone.warning,
                  onInfo: () {},
                ),
                ElsaMetric(
                  label: 'FC máx',
                  value: '188 ppm',
                  tone: ElsaMetricTone.danger,
                  onInfo: () {},
                ),
              ],
            ),
            Row(
              children: [
                ElsaButton(
                  label: 'Ver aviso emergente',
                  variant: ElsaButtonVariant.outlineNeutralMd,
                  onPressed: () =>
                      showElsaToast(context, message: 'Entreno guardado.'),
                ),
                const SizedBox(width: ElsaSpace.space2),
                ElsaButton(
                  label: 'Ver modal',
                  variant: ElsaButtonVariant.outlineNeutralMd,
                  onPressed: () => showElsaDialog<void>(
                    context: context,
                    builder: (context) => ElsaDialog(
                      title: '¿Guardar los cambios?',
                      message:
                          'Si sales ahora, perderás los ajustes de tu plan.',
                      primaryLabel: 'Guardar',
                      onPrimary: () => Navigator.pop(context),
                      secondaryLabel: 'Descartar',
                      onSecondary: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Datos y gráficas',
          padded: false,
          children: [
            const ElsaWeekTracker(
              total: '10 h',
              days: [
                ElsaWeekDay(label: 'Lun', value: '1h'),
                ElsaWeekDay(label: 'Mar', value: '2h'),
                ElsaWeekDay(label: 'Mié', value: '0'),
                ElsaWeekDay(label: 'Jue', value: '1,5'),
                ElsaWeekDay(label: 'Vie', value: '2'),
                ElsaWeekDay(label: 'Sáb', value: '3h'),
                ElsaWeekDay(label: 'Dom', value: '0'),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
              child: ElsaChartCard(
                title: 'Potencia por tramo',
                values: [220, 300, 120, 340, 260, 80, 240, 310, 280],
                maxValue: 400,
                firstLabel: 'T1',
                lastLabel: 'T9',
                reference: 240,
                referenceLabel: 'Prom. 240 W',
                dropIndexes: {5},
                unit: 'W',
              ),
            ),
          ],
        ),
        _Section(
          title: 'Chat',
          children: [
            const ElsaChatThread(
              children: [
                ElsaChatBubble(
                  author: ElsaChatAuthor.coach,
                  title: '¡Buen trabajo!',
                  text: 'Hoy completaste 90 min en Z2. Mañana descansa y el jueves vamos por series.',
                  time: '9:41',
                ),
                ElsaChatBubble(
                  author: ElsaChatAuthor.user,
                  text: '¿Puedo cambiar las series al viernes?',
                  time: '9:42',
                ),
                ElsaTypingIndicator(),
              ],
            ),
            ElsaTextField(
              semanticLabel: 'Mensaje para tu coach',
              placeholder: 'Escribe a tu coach…',
              trailing: ElsaIconButton(
                icon: ElsaIcons.paperPlaneTilt,
                semanticLabel: 'Enviar',
                onPressed: () {},
              ),
            ),
          ],
        ),
        _Section(
          title: 'Planes, pasos y progreso',
          children: [
            const ElsaStepper(
              steps: [
                ElsaStep(
                  title: 'Crea tu cuenta',
                  description: 'Correo y contraseña.',
                  done: true,
                ),
                ElsaStep(
                  title: 'Conecta tu dispositivo',
                  description: 'Garmin, Wahoo o Strava.',
                  done: true,
                ),
                ElsaStep(
                  title: 'Recibe tu plan',
                  description: 'Tu coach lo arma en minutos.',
                ),
              ],
            ),
            const ElsaNumberedSteps(
              steps: ['Paso uno', 'Paso dos', 'Paso tres'],
            ),
            ElsaPlanSelector(
              selectedIndex: s._plan,
              onSelected: (i) => _set(() => s._plan = i),
              options: const [
                ElsaPlanOption(
                  name: 'Mensual',
                  price: r'$45.000',
                  detail: r'$45.000/mes',
                ),
                ElsaPlanOption(
                  name: 'Anual',
                  price: r'$405.000',
                  detail: r'$33.750/mes',
                ),
                ElsaPlanOption(
                  name: 'Trimestral',
                  price: r'$120.000',
                  detail: r'$40.000/mes',
                ),
              ],
            ),
            const ElsaProgressBar(label: 'Objetivo semanal', value: 0.78),
            GestureDetector(
              onTap: () => _set(() => s._page = (s._page + 1) % 3),
              child: ElsaPageIndicator(count: 3, index: s._page),
            ),
            const ElsaDivider(label: 'O'),
            const ElsaBenefitList(
              items: [
                ElsaBenefit(
                  title: 'Planes sin límite',
                  description: 'Ajustados cada semana a tu progreso.',
                ),
                ElsaBenefit(
                  title: 'Coach 24/7',
                  description: 'Pregunta lo que quieras, cuando quieras.',
                ),
              ],
            ),
          ],
        ),
        _Section(
          title: 'Avatar y esqueleto',
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const ElsaAvatar(name: 'Ana'),
                const SizedBox(width: ElsaSpace.space6),
                ElsaAvatar(name: 'Ana', size: 84, onEdit: () {}),
                const SizedBox(width: ElsaSpace.space6),
                const ElsaAvatarStack(
                  names: [
                    'Ana',
                    'Beto',
                    'Caro',
                    'Dani',
                    'Eva',
                    'Fer',
                    'Gabi',
                    'Hugo',
                  ],
                ),
              ],
            ),
            const ElsaSkeletonListItem(),
          ],
        ),
        _Section(
          title: 'Estados de pantalla',
          padded: false,
          children: [
            const ElsaScreenState(
              kind: ElsaScreenStateKind.empty,
              title: 'Aún no hay actividades',
              message: 'Conecta tu reloj o tu app de entrenamiento para verlas aquí.',
            ),
            ElsaScreenState(
              kind: ElsaScreenStateKind.offline,
              title: 'Sin conexión',
              message: 'Revisa tu conexión e inténtalo de nuevo.',
              actionLabel: 'Reintentar',
              onAction: () {},
            ),
            const Center(child: ElsaLoadingElsa()),
          ],
        ),
        _Section(
          title: 'Actividades e integraciones (SD 11.14 y propuestos)',
          children: [
            ElsaDeviceItem(
              name: 'Strava',
              connected: true,
              onToggle: (_) {},
              logoImage: const AssetImage('assets/integrations/strava.png'),
              statusLabel: 'Conectado',
              status: ElsaStatus.success,
              detail: 'Última sincronización: hoy, 6:12 a. m.',
              actions: [
                ElsaDeviceAction(label: 'Sincronizar ahora', onPressed: () {}),
                ElsaDeviceAction(label: 'Desconectar', onPressed: () {}),
              ],
            ),
            const ElsaDeviceItem(
              name: 'Polar',
              connected: true,
              logoImage: AssetImage('assets/integrations/polar.png'),
              statusLabel: 'Sincronizando',
              status: ElsaStatus.info,
              actions: [ElsaDeviceAction(label: 'Sincronizando')],
            ),
            ElsaDeviceItem(
              name: 'Apple Health',
              connected: false,
              onToggle: (_) {},
              statusLabel: 'Permiso denegado',
              status: ElsaStatus.warning,
              actions: [
                ElsaDeviceAction(label: 'Reconectar', onPressed: () {}),
              ],
            ),
            // `Card informativa (SD 11.10)` sin texto (ACT-007).
            ElsaInfoCard(
              title: 'Sincroniza tus salidas automáticamente.',
              actionLabel: 'Conectar',
              onAction: () {},
            ),
            // Estado de pantalla con dos acciones (ACT-004).
            ElsaScreenState(
              kind: ElsaScreenStateKind.error,
              title: 'ERROR DE CONEXION',
              message:
                  'Esta cuenta de Strava ya está conectada a otro perfil de '
                  'ELSA.',
              actionLabel: 'Reintentar',
              onAction: () {},
              secondaryLabel: 'VOLVER AL PERFIL',
              onSecondary: () {},
            ),
          ],
        ),
        _Section(
          title: 'Perfil, datos y zonas (SD 11.18 y propuestos)',
          children: [
            // `Mis zonas (SD 11.18)`; la zona 6 usa el color propuesto.
            const ElsaZoneList(
              header: 'Umbral de referencia: FTP 240 W',
              zones: [
                ElsaZoneItem(
                  name: 'Zona 1 · recuperación activa',
                  range: 'Menos de 132 W',
                ),
                ElsaZoneItem(
                  name: 'Zona 2 · resistencia aeróbica',
                  range: '132 a 180 W',
                ),
                ElsaZoneItem(name: 'Zona 3 · tempo', range: '181 a 216 W'),
                ElsaZoneItem(name: 'Zona 4 · umbral', range: '217 a 252 W'),
                ElsaZoneItem(name: 'Zona 5 · VO2 máx', range: '253 a 288 W'),
                ElsaZoneItem(
                  name: 'Zona 6 · capacidad anaeróbica',
                  range: 'Más de 288 W',
                ),
              ],
            ),
            // Propuesto: campo de selección con hoja de opciones.
            ElsaSelectField<String>(
              label: 'Tipo de documento',
              options: const {
                'Cédula de ciudadanía': 'Cédula de ciudadanía',
                'Pasaporte': 'Pasaporte',
              },
              selected: s._document,
              onChanged: (v) => _set(() => s._document = v),
            ),
            // Propuesto: confirmación al salir con cambios sin guardar.
            ElsaButton(
              label: 'Ver «¿Salir sin guardar?»',
              variant: ElsaButtonVariant.outlineNeutral,
              onPressed: () => showElsaDialog<void>(
                context: context,
                builder: (dialog) => ElsaDialog(
                  title: '¿Salir sin guardar?',
                  message: 'Perderás los cambios que hiciste.',
                  primaryLabel: 'Salir sin guardar',
                  onPrimary: () => Navigator.of(dialog).pop(),
                  secondaryLabel: 'Seguir editando',
                  onSecondary: () => Navigator.of(dialog).pop(),
                ),
              ),
            ),
          ],
        ),
        _Section(
          title: 'Coach IA (COA-003 a COA-007 y propuestos)',
          children: [
            ElsaAgentRow(
              name: 'Mateo Restrepo',
              role: 'Coach IA',
              onTap: () {},
            ),
            // Propuesto: texto con formato mínimo (negrita y viñetas).
            const ElsaChatBubble(
              author: ElsaChatAuthor.coach,
              title: 'Mateo Restrepo',
              text: 'Para recuperar hoy:\n- **Arepa** con huevo\n- Jugo de guayaba',
              time: '6:13',
              animateIn: false,
            ),
            // Propuesto: respuestas rápidas.
            ElsaChatSuggestions(
              suggestions: const ['¿Cómo voy esta semana?', 'Dormí mal'],
              onSelected: (_) {},
            ),
            ElsaChatOptionCard(
              title: 'Elige tu estilo de coaching',
              subtitle: 'Tu coach se adapta a ti',
              options: const [
                ElsaChatOption(
                  title: 'Motivador',
                  body: 'Te celebro cada logro',
                ),
                ElsaChatOption(
                  title: 'Técnico',
                  body: 'Datos y métricas, sin rodeos',
                ),
              ],
              selected: s._coachStyle,
              onSelected: (i) => _set(() => s._coachStyle = i),
              confirmLabel: 'Confirmar estilo',
              onConfirm: s._coachStyle == null ? null : () {},
            ),
            for (final st in ElsaProposalState.values)
              ElsaProposalCard(
                title: 'Suavizar · ${st.name}',
                rows: const [
                  ElsaDataRow('Carga planificada', 'TSS 68'),
                  ElsaDataRow('Carga propuesta', 'TSS 52'),
                ],
                explanation:
                    'Bajamos la intensidad de esta sesión. Nada cambia sin '
                    'confirmar.',
                state: st,
                confirmLabel: 'Confirmar',
                cancelLabel: 'Cancelar',
                appliedLabel: 'Cambio ya aplicado',
                rejectedLabel: 'Propuesta descartada',
                errorText: 'No se pudo aplicar la acción. Inténtalo de nuevo.',
                onConfirm: () {},
                onCancel: () {},
              ),
            // Propuesto: resumen de sesión o métricas.
            const ElsaChatDataCard(
              title: 'Tus métricas',
              rows: [
                ElsaDataRow('FTP', '250 W'),
                ElsaDataRow('Carga semanal', 'TSS 420'),
              ],
            ),
            ElsaQuotaCard(
              title: 'Usaste tu mensaje de hoy',
              body: 'Vuelves a tener mañana a las 12:00 a. m.',
              actionLabel: 'Quiero ser Pro',
              onAction: () {},
            ),
            const ElsaNotice(
              message: 'No pudimos enviar tu mensaje.',
              kind: ElsaNoticeKind.danger,
            ),
            const ElsaNotice(
              message: 'El coach no está disponible ahora.',
              kind: ElsaNoticeKind.info,
            ),
            // «Detener» es propuesto: tócalo para alternar.
            ElsaChatInput(
              controller: s._coachInput,
              placeholder: 'Pregúntale a Mateo Restrepo...',
              replying: s._coachReplying,
              onStop: () => _set(() => s._coachReplying = false),
              onSend: () => _set(() => s._coachReplying = true),
            ),
          ],
        ),
        _Section(
          title: 'Feed social (FEED-002 a FEED-014 y propuestos)',
          children: [
            for (final route in [true, false])
              ElsaActivityCard(
                header: ElsaAuthorHeader(
                  name: route ? 'Laura Gómez' : 'Carlos Mejía',
                  detail: 'hace 2 h',
                  icon: route ? ElsaIcons.bicycle : ElsaIcons.personSimpleRun,
                  iconLabel: route ? 'Ciclismo' : 'Running',
                ),
                title: route ? 'Rodada de la mañana' : 'Fondo suave',
                media: [
                  route
                      ? const ElsaActivityPanel.route(label: 'Mapa de ruta')
                      : const ElsaActivityPanel.heartRate(
                          label: 'Frecuencia cardiaca',
                        ),
                ],
                metrics: const [
                  ElsaMetric(label: 'Distancia', value: '32,4 km'),
                  ElsaMetric(label: 'Tiempo', value: '1:09 h'),
                ],
                reactions: ElsaReactionBar(
                  likes: s._liked && route ? '4' : (route ? '3' : '0'),
                  comments: '1',
                  liked: s._liked && route,
                  likeLabel: 'Me gusta',
                  commentLabel: 'Comentarios',
                  shareLabel: 'Compartir',
                  onLike: () => _set(() => s._liked = !s._liked),
                  onComment: () {},
                  onShare: () {},
                ),
                footnote: route ? null : 'Sé el primero en dar me gusta',
              ),
            ElsaAthleteRow(
              name: 'Andrés Rojas',
              detail: 'Intermedio · Colombia',
              action: ElsaFollowButton(
                label: s._following ? 'Siguiendo' : 'Seguir',
                following: s._following,
                onPressed: () => _set(() => s._following = !s._following),
              ),
            ),
            // Propuestos: foto, comentario y final de la lista.
            const ElsaPostPhoto(
              image: AssetImage('no-existe.png'),
              semanticLabel: 'Foto de la actividad',
              errorLabel: 'No se pudo cargar la foto',
            ),
            ElsaCommentTile(
              name: 'Julián Mora',
              detail: 'hace 1 h',
              text: '¡Qué buena salida!',
              actionLabel: 'Eliminar',
              onAction: () {},
            ),
            const ElsaListFooter.loading(),
            ElsaListFooter.message(
              message: 'No pudimos cargar más.',
              actionLabel: 'Reintentar',
              onAction: () {},
            ),
          ],
        ),
        const _Section(
          title: 'Clubes',
          children: [
            ElsaClubHeader(
              name: 'Elsa Club',
              detail: 'Público · 184 miembros · Miembro',
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ElsaClubTile(name: 'Elsa Club', onTap: _noop),
                SizedBox(width: ElsaSpace.space3),
                ElsaClubTile(name: 'Grupeta La Calera', onTap: _noop),
              ],
            ),
            ElsaMediaListItem(
              title: 'Elsa Club',
              detail: 'Ciclismo · 184 miembros · Miembro',
              onTap: _noop,
            ),
            ElsaRequestsCard(
              title: 'Solicitudes pendientes (2)',
              acceptLabel: 'Aceptar',
              rejectLabel: 'Rechazar',
              rows: [
                ElsaRequestRow(
                  name: 'Carlos Mejía',
                  onAccept: _noop,
                  onReject: _noop,
                ),
                ElsaRequestRow(
                  name: 'Valentina Cárdenas',
                  onAccept: _noop,
                  onReject: _noop,
                ),
              ],
            ),
            ElsaHighlightCard.text(
              text: 'Este domingo salimos 6:00 a. m. en punto.',
              pinned: 'Fijado',
            ),
            ElsaHighlightCard.photo(
              text: 'Así cerramos la rodada del domingo.',
              panelLabel: 'Foto del club',
            ),
            ElsaHighlightCard.route(
              text: 'Ruta al Alto de Patios · 42 km · 1.100 m D+',
              panelLabel: 'Mapa de ruta',
            ),
            ElsaFactLine(
              icon: ElsaIcons.calendarDots,
              text: 'dom 13 dic, 6:00 a. m.',
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: ElsaAvatarStack(names: ['Ana', 'Beto', 'Caro'], total: 8),
            ),
            ElsaProgressBar(
              value: 0.7,
              label: 'Tiempo transcurrido',
              muted: true,
            ),
            ElsaChatBubble.person(
              person: 'Ana Restrepo',
              text: '¿Quién se apunta el domingo?',
              time: '6:10',
            ),
            ElsaCtaCard(
              icon: ElsaIcons.medal,
              title: '20% en tienda',
              body: 'Por tus 3 eventos con el club · vence el 7 mar 2027',
            ),
            Center(child: ElsaCodePanel(label: 'QR de redención')),
          ],
        ),
        const _Section(
          title: 'Retos',
          children: [
            ElsaPaceLine(text: 'Necesitas 1 cada 9 días', signal: 'alcanzable'),
            ElsaStatusBox(label: 'Participando'),
            Column(
              children: [
                ElsaRankingRow(
                  position: 1,
                  name: 'Julián Mora',
                  value: '160 km',
                  first: true,
                  onTap: _noop,
                ),
                SizedBox(height: ElsaSpace.space0_5),
                ElsaRankingRow(
                  position: 2,
                  name: 'Laura Gómez (tú)',
                  value: '89,4 km',
                  mine: true,
                ),
                SizedBox(height: ElsaSpace.space0_5),
                ElsaRankingRow(
                  position: 3,
                  name: 'Deportista',
                  value: '84 km',
                  last: true,
                ),
              ],
            ),
            ElsaListGroup(
              title: 'Reglas',
              rows: [
                ElsaListRow(
                  label: 'Desempate',
                  value: 'Quien llegó primero a la meta',
                  maxLines: 2,
                ),
              ],
            ),
            Center(child: ElsaCelebration(semanticLabel: 'Meta cumplida')),
          ],
        ),
        const _Section(
          title: 'Eventos (EVT-002 a EVT-032 y propuestos)',
          children: [
            ElsaMonthHeader(label: 'Noviembre 2026 · 2'),
            ElsaEventCard(
              title: 'Medio Fondo UCI World Series - Medellín',
              when: 'dom 29 nov · 6:00 · Avanzado · punto por confirmar',
              badges: [(label: 'OFICIAL', status: ElsaStatus.info)],
              facts: '90 km · 37 inscritos',
              actionLabel: 'Inscribirme',
              onAction: _noop,
              onTap: _noop,
            ),
            ElsaEventCard(
              title: 'Trotada ELSA',
              when: 'dom 29 nov · 6:00 · Principiante',
              badges: [(label: 'Cupo lleno', status: ElsaStatus.danger)],
              facts: '7,1 km · 50 / 50',
              onTap: _noop,
            ),
            ElsaEventCard(
              title: 'Rodada ELSA',
              when: 'sáb 5 dic · 6:00 · Intermedio',
              badges: [(label: 'Cancelado', status: ElsaStatus.danger)],
              facts: '49,3 km',
              muted: true,
            ),
            ElsaEventCapacity(label: '37 / 100 inscritos', value: 0.37),
            ElsaRulesList(
              rules: [
                'Llevar casco obligatorio',
                'Bicicleta en buenas condiciones',
              ],
              onRemove: _noopIndex,
              removeLabel: _removeRule,
            ),
            ElsaRaffleCard(
              overline: 'Sorteo · cierra el vie 20 nov',
              title: 'Estás participando',
              message: 'Ya estás en el sorteo por estar inscrito.',
              prize: 'Premio: Casco de ruta',
              footer: '37 participantes · 3 % de probabilidad',
            ),
            ElsaCheckInResult(
              label: 'VÁLIDO',
              status: ElsaStatus.success,
              title: 'Laura Gómez · Inscripción general',
              lines: ['Pago en línea', 'Entrada registrada a las 6:10'],
            ),
            ElsaCheckInResult(
              label: 'YA USADO',
              status: ElsaStatus.warning,
              lines: ['Entró a las 6:10', 'La validó Andrés Rojas'],
            ),
          ],
        ),
        const _Section(
          title: 'Notificaciones (NOT-001, NOT-005 y propuestos)',
          children: [
            ElsaHeaderSheet(
              header: ElsaSheetHeader(
                title: 'Notificaciones',
                closeLabel: 'Cerrar',
                actionLabel: 'Marcar todas',
                onAction: _noop,
                onClose: _noop,
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElsaGroupHeader(label: 'Hoy'),
                  ElsaSwipeToDelete(
                    key: ValueKey('galeria-notificacion'),
                    label: 'Borrar',
                    onDelete: _noop,
                    child: ElsaNotificationItem(
                      title: 'Nueva rodada en Club Gran Fondo',
                      body:
                          'Club Gran Fondo ha programado: Rodada ELSA x '
                          'Ālma — 22 nov',
                      age: 'hace 5 min',
                      unread: true,
                      newLabel: 'Nueva',
                      onTap: _noop,
                    ),
                  ),
                  ElsaNotificationItem(
                    title: 'Solicitud de unión al club',
                    body: 'Andrés Rojas quiere unirse a Club Gran Fondo',
                    age: 'hace 2 h',
                    unread: true,
                    newLabel: 'Nueva',
                    actions: ElsaNotificationActions(
                      acceptLabel: 'Aceptar',
                      declineLabel: 'Rechazar',
                      onAccept: _noop,
                      onDecline: _noop,
                    ),
                  ),
                  ElsaGroupHeader(label: 'Ayer'),
                  ElsaNotificationItem(
                    title: 'Laura Gómez te invitó a un evento',
                    age: 'hace 1 día',
                    status: 'Aceptada',
                  ),
                  ElsaNotificationItem(
                    title: 'A Ana Restrepo le gustó tu actividad',
                    body: 'Este contenido ya no está disponible',
                    age: 'hace 3 días',
                    unavailable: true,
                  ),
                ],
              ),
            ),
            ElsaInAppNotice(
              title: 'Julián Mora le dio me gusta a tu actividad',
              body: 'Toca para verla',
              closeLabel: 'Cerrar',
              onTap: _noop,
              onClose: _noop,
            ),
          ],
        ),
      ],
    );
  }
}

void _noopIndex(int _) {}

String _removeRule(String rule) => 'Quitar la regla «$rule»';

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
    this.padded = true,
  });

  final String title;
  final List<Widget> children;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final pad = padded ? ElsaSpace.space4 : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: ElsaSpace.space8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ElsaSpace.space4),
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: context.elsaText.labelCaps.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: ElsaSpace.space3),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: ElsaSpace.space3),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: children[i],
            ),
          ],
        ],
      ),
    );
  }
}

void _noop() {}
