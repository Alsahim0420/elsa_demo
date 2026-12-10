import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_icons.dart';

/// `Perfil de la sesión (SD 11.18)`: espacio del gráfico de un bloque de
/// sesión mientras no hay datos para dibujarlo.
///
/// Alto 160, fondo `data.bg`, radio 10; ChartBar 24 `text.secondary`
/// centrado y debajo, a 8, el pie en `caption` `text.secondary`
/// («10 min en zona 1»).
class ElsaSessionProfile extends StatelessWidget {
  const ElsaSessionProfile({super.key, required this.caption, this.label});

  final String caption;

  /// Nombre del bloque para lectores de pantalla («Calentamiento»).
  final String? label;

  static const double height = 160;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    return Semantics(
      container: true,
      label: label == null ? caption : '$label: $caption',
      child: ExcludeSemantics(
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: c.dataBg,
            borderRadius: ElsaRadius.mdAll,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ElsaIcons.chartBar,
                size: ElsaSize.iconLg,
                color: c.textSecondary,
              ),
              const SizedBox(height: ElsaSpace.space2),
              Text(
                caption,
                style: context.elsaText.caption.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Perfil de altimetría de una ruta (propuesto: en Penpot es una imagen de
/// «altimetría»).
///
/// Mismo marco que [ElsaSessionProfile] (alto 160, `data.bg`, radio 10);
/// línea `data.primary` de 2 con relleno al 40 % que se desvanece hacia
/// abajo, y las etiquetas de inicio y fin en `caption` `data.axis`. Se
/// dibuja de izquierda a derecha (600 ms; sin animación con movimiento
/// reducido).
class ElsaElevationProfile extends StatelessWidget {
  const ElsaElevationProfile({
    super.key,
    required this.points,
    required this.semanticLabel,
    this.startLabel,
    this.endLabel,
  });

  /// x = distancia, y = altura. Al menos dos puntos.
  final List<Offset> points;

  /// Resumen para lectores de pantalla («42,1 km · 480 m D+»).
  final String semanticLabel;
  final String? startLabel;
  final String? endLabel;

  static const double height = 160;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final reduce = ElsaMotion.reduce(context);
    final axis = t.caption.copyWith(color: c.dataAxis);
    return Semantics(
      container: true,
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Container(
          height: height,
          padding: const EdgeInsets.all(ElsaSpace.space3),
          decoration: BoxDecoration(
            color: c.dataBg,
            borderRadius: ElsaRadius.mdAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduce ? 1 : 0, end: 1),
                  duration: reduce ? Duration.zero : ElsaMotion.chart,
                  curve: ElsaMotion.standard,
                  builder: (context, progress, _) => CustomPaint(
                    size: Size.infinite,
                    painter: _ElevationPainter(
                      points: points,
                      progress: progress,
                      line: c.dataPrimary,
                      grid: c.dataGrid,
                    ),
                  ),
                ),
              ),
              if (startLabel != null || endLabel != null) ...[
                const SizedBox(height: ElsaSpace.space1),
                Row(
                  children: [
                    Text(startLabel ?? '', style: axis),
                    const Spacer(),
                    Text(endLabel ?? '', style: axis),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ElevationPainter extends CustomPainter {
  _ElevationPainter({
    required this.points,
    required this.progress,
    required this.line,
    required this.grid,
  });

  final List<Offset> points;
  final double progress;
  final Color line;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = ElsaBorderWidth.defaultWidth;
    for (var i = 0; i <= 2; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (points.length < 2) return;

    final minX = points.first.dx, maxX = points.last.dx;
    var minY = points.map((p) => p.dy).reduce(math.min);
    var maxY = points.map((p) => p.dy).reduce(math.max);
    if (maxY - minY < 1) {
      minY -= 1;
      maxY += 1;
    }
    final spanX = maxX - minX <= 0 ? 1 : maxX - minX;
    Offset map(Offset p) => Offset(
      (p.dx - minX) / spanX * size.width,
      size.height - (p.dy - minY) / (maxY - minY) * size.height * 0.9,
    );

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final o = map(points[i]);
      i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width * progress, size.height));
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            line.withValues(alpha: ElsaOpacity.dataFill),
            line.withValues(alpha: 0),
          ],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = ElsaBorderWidth.stepper
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ElevationPainter old) =>
      old.progress != progress ||
      old.points != points ||
      old.line != line ||
      old.grid != grid;
}
