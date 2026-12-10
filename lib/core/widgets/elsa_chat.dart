import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';

/// Quién escribe un mensaje del chat.
enum ElsaChatAuthor { coach, user }

/// `Componentes / Chat / Conversación` · burbuja de mensaje.
///
/// Coach a la izquierda con avatar verde de 24 (separación 8), fondo
/// `bg.bubble-coach`, radio 12 con la esquina superior izquierda en 0.
/// Usuario a la derecha, fondo `bg.bubble-user`, esquina superior derecha en
/// 0. Padding 12 × 16, ancho máximo de texto 256. Título opcional 14/700,
/// texto 14/400 y hora 12/400. Entra con fundido + subida de 8 px en 150 ms.
class ElsaChatBubble extends StatelessWidget {
  const ElsaChatBubble({
    super.key,
    required this.author,
    required this.text,
    this.title,
    this.time,
    this.animateIn = true,
  });

  final ElsaChatAuthor author;
  final String text;
  final String? title;

  /// Hora ya formateada («9:41»).
  final String? time;
  final bool animateIn;

  static const double _maxTextWidth = 256;
  static const Radius _r = Radius.circular(ElsaRadius.lg);

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final isCoach = author == ElsaChatAuthor.coach;

    final bubble = Container(
      constraints: const BoxConstraints(
        maxWidth: _maxTextWidth + ElsaSpace.space4 * 2,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space3,
      ),
      decoration: BoxDecoration(
        color: isCoach ? c.bgBubbleCoach : c.bgBubbleUser,
        borderRadius: isCoach
            ? const BorderRadius.only(
                topRight: _r,
                bottomRight: _r,
                bottomLeft: _r,
              )
            : const BorderRadius.only(
                topLeft: _r,
                bottomRight: _r,
                bottomLeft: _r,
              ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: t.bodySm.copyWith(fontWeight: ElsaFontWeight.bold),
            ),
            SizedBox(height: isCoach ? ElsaSpace.space2 : ElsaSpace.space1),
          ],
          Text(text, style: t.bodySm),
          if (time != null) ...[
            SizedBox(height: isCoach ? ElsaSpace.space2 : ElsaSpace.space1),
            Text(time!, style: t.label),
          ],
        ],
      ),
    );

    final row = Semantics(
      label: isCoach ? 'Coach' : 'Tú',
      child: Row(
        mainAxisAlignment: isCoach
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isCoach) ...[
            Container(
              width: ElsaSize.iconLg,
              height: ElsaSize.iconLg,
              decoration: BoxDecoration(
                color: c.bgBrand,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: ElsaSpace.space2),
          ],
          Flexible(child: bubble),
        ],
      ),
    );

    if (!animateIn) return row;
    return _EnterTransition(child: row);
  }
}

class _EnterTransition extends StatelessWidget {
  const _EnterTransition({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduce = ElsaMotion.reduce(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: reduce ? ElsaMotion.instant : ElsaMotion.fast,
      curve: ElsaMotion.enter,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: reduce
            ? child
            : Transform.translate(offset: Offset(0, 8 * (1 - v)), child: child),
      ),
      child: child,
    );
  }
}

/// «Coach escribiendo»: tres puntos de 6 `text.secondary` (separación 6) en
/// una burbuja `bg.bubble-coach` de radio 12, ciclo de 1,2 s.
class ElsaTypingIndicator extends StatefulWidget {
  const ElsaTypingIndicator({super.key});

  @override
  State<ElsaTypingIndicator> createState() => _ElsaTypingIndicatorState();
}

class _ElsaTypingIndicatorState extends State<ElsaTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: ElsaMotion.loop,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final reduce = ElsaMotion.reduce(context);
    return Semantics(
      label: 'El coach está escribiendo',
      liveRegion: true,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: ElsaSpace.space4,
            vertical: ElsaSpace.space3,
          ),
          decoration: BoxDecoration(
            color: c.bgBubbleCoach,
            borderRadius: ElsaRadius.lgAll,
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: ElsaSpace.space1_5),
                  Opacity(
                    opacity: reduce ? 1 : _dotOpacity(i),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: c.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Cada punto se enciende por turnos dentro del ciclo.
  double _dotOpacity(int i) {
    final phase = (_controller.value - i / 3) % 1;
    return phase < 1 / 3 ? 1 : ElsaOpacity.inactive;
  }
}

/// Lista de mensajes con la separación del sistema (20 entre mensajes).
class ElsaChatThread extends StatelessWidget {
  const ElsaChatThread({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: ElsaSpace.space5),
          children[i],
        ],
      ],
    );
  }
}
