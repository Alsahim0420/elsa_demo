import 'package:material_ui/material_ui.dart';

import '../theme/theme.dart';
import 'elsa_avatar.dart';
import 'elsa_badge.dart';
import 'elsa_button.dart';
import 'elsa_card.dart';
import 'elsa_icons.dart';
import 'elsa_pressable.dart';
import 'elsa_progress.dart';

// Componentes del Club ELSA (CLB-011 a CLB-022). Reciben textos ya hechos:
// no saben de puntos ni de reglas.

/// Saldo para gastar (CLB-011): etiqueta, cifra grande y su equivalente en
/// dinero. [footer] lleva, por ejemplo, el saldo de marcas.
class ElsaPointsBalanceCard extends StatelessWidget {
  const ElsaPointsBalanceCard({
    super.key,
    required this.label,
    required this.points,
    required this.unit,
    this.equivalent,
    this.footer,
    this.onTap,
  });

  /// «Puntos para gastar».
  final String label;

  /// «8.500».
  final String points;

  /// «puntos».
  final String unit;

  /// «Equivalen a $ 85.000».
  final String? equivalent;
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      onTap: onTap,
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  ElsaIcons.coins,
                  size: ElsaSize.iconSm,
                  color: c.textBrand,
                ),
                const SizedBox(width: ElsaSpace.space2),
                Expanded(
                  child: Text(
                    label,
                    style: t.bodySm.copyWith(color: c.textSecondary),
                  ),
                ),
                if (onTap != null)
                  Icon(
                    ElsaIcons.caretRight,
                    size: ElsaSize.iconSm,
                    color: c.textSecondary,
                  ),
              ],
            ),
            const SizedBox(height: ElsaSpace.space2),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: ElsaSpace.space2,
              children: [
                Text(points, style: t.metricLg),
                Padding(
                  padding: const EdgeInsets.only(bottom: ElsaSpace.space1),
                  child: Text(unit, style: t.bodySm),
                ),
              ],
            ),
            if (equivalent != null) ...[
              const SizedBox(height: ElsaSpace.space1),
              Text(
                equivalent!,
                style: t.bodySm.copyWith(color: c.textSecondary),
              ),
            ],
            if (footer != null) ...[
              const SizedBox(height: ElsaSpace.space3),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Nivel y avance al siguiente (CLB-011).
class ElsaLevelProgress extends StatelessWidget {
  const ElsaLevelProgress({
    super.key,
    required this.level,
    required this.points,
    required this.value,
    this.message,
    this.badge,
  });

  /// «Nivel 2».
  final String level;

  /// «1.500 puntos de nivel».
  final String points;

  /// De 0 a 1 (en el nivel máximo, 1).
  final double value;

  /// «Te faltan 8.500 puntos para el nivel 3.»
  final String? message;

  /// «Pro», «Máximo»…
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(ElsaIcons.medal, size: ElsaSize.iconLg, color: c.textBrand),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(level, style: t.titleMd),
                    Text(
                      points,
                      style: t.bodySm.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                ElsaBadge(label: badge!, status: ElsaStatus.success),
            ],
          ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaProgressBar(value: value, label: level),
          if (message != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(message!, style: t.bodySm.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}

/// Fila del historial de puntos (CLB-012): título, fecha y tipo, y los
/// puntos con signo (verde si suman).
class ElsaPointsMovementRow extends StatelessWidget {
  const ElsaPointsMovementRow({
    super.key,
    required this.title,
    required this.detail,
    required this.points,
    required this.positive,
    this.icon,
  });

  final String title;

  /// «8 dic 2026 · Ganados».
  final String detail;

  /// «+450».
  final String points;
  final bool positive;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space3),
        child: Row(
          children: [
            Container(
              width: ElsaSize.controlMd,
              height: ElsaSize.controlMd,
              decoration: BoxDecoration(
                color: positive ? c.statusSuccessBg : c.bgSurfaceRaised,
                borderRadius: ElsaRadius.fullAll,
              ),
              child: Icon(
                icon ?? (positive ? ElsaIcons.plus : ElsaIcons.minus),
                size: ElsaSize.iconSm,
                color: positive ? c.statusSuccessFg : c.textSecondary,
              ),
            ),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: t.bodySmMedium),
                  const SizedBox(height: ElsaSpace.space0_5),
                  Text(
                    detail,
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ElsaSpace.space2),
            Text(
              points,
              style: t.bodySmSemibold.copyWith(
                color: positive ? c.textBrand : c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Aviso de puntos por vencer (CLB-012 · Aviso de vencimiento).
class ElsaExpiringLotNotice extends StatelessWidget {
  const ElsaExpiringLotNotice({
    super.key,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  /// «150 puntos vencen en 7 días. Úsalos en la tienda.»
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Container(
      padding: const EdgeInsets.all(ElsaSpace.space3),
      decoration: BoxDecoration(
        color: c.statusWarningBg,
        borderRadius: ElsaRadius.lgAll,
      ),
      child: Row(
        children: [
          Icon(
            ElsaIcons.hourglass,
            size: ElsaSize.iconMd,
            color: c.statusWarningFg,
          ),
          const SizedBox(width: ElsaSpace.space2),
          Expanded(
            child: Text(
              message,
              style: t.bodySm.copyWith(color: c.statusWarningFg),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: ElsaSpace.space2),
            ElsaButton(
              label: actionLabel!,
              variant: ElsaButtonVariant.text,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Saldo de una marca (CLB-012 · Saldos por marca): solo se gasta en sus
/// productos.
class ElsaBrandBalanceRow extends StatelessWidget {
  const ElsaBrandBalanceRow({
    super.key,
    required this.brand,
    required this.points,
    this.detail,
    this.onTap,
  });

  final String brand;

  /// «450 puntos».
  final String points;

  /// «Vence el 6 dic 2027».
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaPressable(
      onTap: onTap,
      isButton: onTap != null,
      dimWhenDisabled: false,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space3),
        child: Row(
          children: [
            ElsaAvatar(name: brand, size: ElsaSize.controlMd),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(brand, style: t.bodySmMedium),
                  if (detail != null)
                    Text(
                      detail!,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
            Text(points, style: t.bodySmSemibold),
            if (onTap != null) ...[
              const SizedBox(width: ElsaSpace.space1),
              Icon(
                ElsaIcons.caretRight,
                size: ElsaSize.iconSm,
                color: c.textSecondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Precio en puntos y dinero (CLB-015): precio de lista tachado, descuento,
/// precio final y lo que se puede pagar con puntos.
class ElsaPointsPrice extends StatelessWidget {
  const ElsaPointsPrice({
    super.key,
    required this.price,
    this.listPrice,
    this.discount,
    this.points,
    this.large = false,
  });

  /// «$ 170.100».
  final String price;

  /// «$ 189.000» (tachado si hay descuento).
  final String? listPrice;

  /// «-10 %».
  final String? discount;

  /// «Hasta 6.804 puntos».
  final String? points;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: ElsaSpace.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(price, style: large ? t.metricLg : t.bodySmSemibold),
              if (listPrice != null)
                Text(
                  listPrice!,
                  style: t.caption.copyWith(
                    color: c.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              if (discount != null)
                Text(
                  discount!,
                  style: t.captionBold.copyWith(color: c.textBrand),
                ),
            ],
          ),
          if (points != null) ...[
            const SizedBox(height: ElsaSpace.space0_5),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  ElsaIcons.coins,
                  size: ElsaSize.iconXs,
                  color: c.textBrand,
                ),
                const SizedBox(width: ElsaSpace.space1),
                Flexible(
                  child: Text(
                    points!,
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Tarjeta de producto del catálogo (CLB-015). Sin foto: un hueco con
/// icono, como en Penpot.
class ElsaProductCard extends StatelessWidget {
  const ElsaProductCard({
    super.key,
    required this.name,
    required this.price,
    required this.onTap,
    this.caption,
    this.badge,
    this.icon = ElsaIcons.storefront,
  });

  final String name;

  /// Normalmente un [ElsaPointsPrice].
  final Widget price;
  final VoidCallback? onTap;

  /// Marca o categoría.
  final String? caption;

  /// «Agotado».
  final String? badge;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      onTap: onTap,
      semanticLabel: name,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: c.bgSurfaceRaised,
              borderRadius: ElsaRadius.mdAll,
            ),
            child: Icon(icon, size: ElsaSize.iconLg, color: c.textSecondary),
          ),
          const SizedBox(width: ElsaSpace.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (caption != null)
                  Text(
                    caption!.toUpperCase(),
                    style: t.labelCaps.copyWith(color: c.textSecondary),
                  ),
                Text(name, style: t.bodySmSemibold),
                const SizedBox(height: ElsaSpace.space1),
                price,
                if (badge != null) ...[
                  const SizedBox(height: ElsaSpace.space2),
                  ElsaBadge(label: badge!, status: ElsaStatus.danger),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Línea de [ElsaCartSummary].
class ElsaSummaryLine {
  const ElsaSummaryLine(this.label, this.value, {this.highlight = false});
  final String label;
  final String value;

  /// En verde (p. ej. «Puntos usados»).
  final bool highlight;
}

/// Resumen del carrito (CLB-016): subtotal, puntos usados y total.
class ElsaCartSummary extends StatelessWidget {
  const ElsaCartSummary({
    super.key,
    required this.lines,
    required this.totalLabel,
    required this.total,
    this.note,
  });

  final List<ElsaSummaryLine> lines;
  final String totalLabel;
  final String total;

  /// «Tope en esta compra: 6.804 puntos».
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    Widget row(String label, String value, TextStyle style, {Color? color}) =>
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space1),
            child: Row(
              children: [
                Expanded(child: Text(label, style: style)),
                const SizedBox(width: ElsaSpace.space2),
                Text(value, style: style.copyWith(color: color)),
              ],
            ),
          ),
        );
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final l in lines)
            row(
              l.label,
              l.value,
              t.bodySm,
              color: l.highlight ? c.textBrand : null,
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space2),
            child: Divider(height: 1, color: c.borderDefault),
          ),
          row(totalLabel, total, t.titleMd),
          if (note != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(note!, style: t.caption.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}

/// Paso de [ElsaOrderStatus].
class ElsaOrderStep {
  const ElsaOrderStep({required this.title, this.date, this.done = false});
  final String title;
  final String? date;
  final bool done;
}

/// Estado de un pedido (CLB-017): insignia y, si hay, los pasos (pagado,
/// enviado, entregado).
class ElsaOrderStatus extends StatelessWidget {
  const ElsaOrderStatus({
    super.key,
    required this.label,
    required this.status,
    this.steps = const [],
  });

  final String label;
  final ElsaStatus status;
  final List<ElsaOrderStep> steps;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElsaBadge(label: label, status: status),
        for (var i = 0; i < steps.length; i++)
          MergeSemantics(
            child: Padding(
              padding: EdgeInsets.only(
                top: i == 0 ? ElsaSpace.space3 : ElsaSpace.space2,
              ),
              child: Row(
                children: [
                  Icon(
                    steps[i].done ? ElsaIcons.checkCircle : ElsaIcons.clock,
                    size: ElsaSize.iconMd,
                    color: steps[i].done ? c.textBrand : c.textSecondary,
                  ),
                  const SizedBox(width: ElsaSpace.space2),
                  Expanded(
                    child: Text(
                      steps[i].title,
                      style: t.bodySm.copyWith(
                        color: steps[i].done ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                  ),
                  if (steps[i].date != null)
                    Text(
                      steps[i].date!,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Tarjeta de referidos (CLB-022): enlace, premios por plan y compartir.
class ElsaReferralCard extends StatelessWidget {
  const ElsaReferralCard({
    super.key,
    required this.title,
    required this.link,
    required this.rewards,
    required this.actionLabel,
    required this.onShare,
    this.message,
    this.copyLabel,
    this.onCopy,
  });

  final String title;
  final String? message;

  /// «elsa360.com/r/LAURA7Q».
  final String link;

  /// Plan → puntos («Anual», «+100»).
  final List<(String, String)> rewards;
  final String actionLabel;
  final VoidCallback? onShare;
  final String? copyLabel;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return ElsaCard(
      padding: const EdgeInsets.all(ElsaSpace.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(ElsaIcons.gift, size: ElsaSize.iconLg, color: c.textBrand),
              const SizedBox(width: ElsaSpace.space2),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(title, style: t.titleMd),
                ),
              ),
            ],
          ),
          if (message != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(message!, style: t.bodySm.copyWith(color: c.textSecondary)),
          ],
          const SizedBox(height: ElsaSpace.space3),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ElsaSpace.space3,
              vertical: ElsaSpace.space2,
            ),
            decoration: BoxDecoration(
              color: c.bgSurfaceRaised,
              borderRadius: ElsaRadius.mdAll,
            ),
            child: Row(
              children: [
                Expanded(child: SelectableText(link, style: t.bodySmMedium)),
                if (onCopy != null)
                  ElsaButton(
                    label: copyLabel ?? '',
                    icon: ElsaIcons.copy,
                    variant: ElsaButtonVariant.textBrand,
                    onPressed: onCopy,
                  ),
              ],
            ),
          ),
          const SizedBox(height: ElsaSpace.space3),
          for (final (plan, points) in rewards)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space1),
                child: Row(
                  children: [
                    Expanded(child: Text(plan, style: t.bodySm)),
                    Text(
                      points,
                      style: t.bodySmSemibold.copyWith(color: c.textBrand),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: ElsaSpace.space3),
          ElsaButton(
            label: actionLabel,
            icon: ElsaIcons.shareNetwork,
            expand: true,
            onPressed: onShare,
          ),
        ],
      ),
    );
  }
}

/// Beneficio de nivel (CLB-019): icono, título, detalle y su estado
/// («Activo», «Reclamar», «Pronto», «Solo para Pro»).
class ElsaBenefitRow extends StatelessWidget {
  const ElsaBenefitRow({
    super.key,
    required this.icon,
    required this.title,
    this.detail,
    this.status,
    this.statusKind = ElsaStatus.success,
    this.locked = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? detail;
  final String? status;
  final ElsaStatus statusKind;

  /// Bloqueado por plan o nivel: icono de candado y texto apagado.
  final bool locked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    final fg = locked ? c.textSecondary : c.textPrimary;
    return ElsaPressable(
      onTap: onTap,
      isButton: onTap != null,
      dimWhenDisabled: false,
      semanticLabel: [title, ?detail, ?status].join('. '),
      builder: (context, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: ElsaSpace.space3),
        child: Row(
          children: [
            Container(
              width: ElsaSize.controlMd,
              height: ElsaSize.controlMd,
              decoration: BoxDecoration(
                color: locked ? c.bgSurfaceRaised : c.statusSuccessBg,
                borderRadius: ElsaRadius.fullAll,
              ),
              child: Icon(
                locked ? ElsaIcons.lock : icon,
                size: ElsaSize.iconMd,
                color: locked ? c.textSecondary : c.statusSuccessFg,
              ),
            ),
            const SizedBox(width: ElsaSpace.space3),
            Expanded(
              child: ExcludeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: t.bodySmMedium.copyWith(color: fg)),
                    if (detail != null)
                      Text(
                        detail!,
                        style: t.caption.copyWith(color: c.textSecondary),
                      ),
                  ],
                ),
              ),
            ),
            if (status != null) ...[
              const SizedBox(width: ElsaSpace.space2),
              ExcludeSemantics(
                child: ElsaBadge(label: status!, status: statusKind),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Código canjeable (salida gratis CLB-019 y bono de carrera CLB-018): el
/// código grande en una caja `bg.surface-inset`, se puede seleccionar.
class ElsaCouponCode extends StatelessWidget {
  const ElsaCouponCode({super.key, required this.code, this.caption});

  final String code;

  /// «Válido hasta el 16 jun 2027».
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = context.elsaColors;
    final t = context.elsaText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ElsaSpace.space4,
        vertical: ElsaSpace.space5,
      ),
      decoration: BoxDecoration(
        color: c.bgSurfaceInset,
        borderRadius: ElsaRadius.lgAll,
        border: Border.all(color: c.borderBrand),
      ),
      child: Column(
        children: [
          SelectableText(
            code,
            textAlign: TextAlign.center,
            style: t.titleSection.copyWith(color: c.textBrand),
          ),
          if (caption != null) ...[
            const SizedBox(height: ElsaSpace.space2),
            Text(
              caption!,
              textAlign: TextAlign.center,
              style: t.caption.copyWith(color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
