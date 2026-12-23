import 'package:evenement_app/models/event.dart';
import 'package:evenement_app/theme/app_theme.dart';
import 'package:evenement_app/utils/format.dart';
import 'package:evenement_app/widgets/leaf_pattern.dart';
import 'package:flutter/material.dart';

// Carte en forme de billet : l'affiche en haut, le prix sur le talon détachable.
class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;

  const EventCard({super.key, required this.event, this.onTap});

  // Hauteur du talon détachable, sous la ligne de découpe.
  static const _stubHeight = 46.0;

  static const _months = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(event.startDate)?.toLocal();
    final card = Card(
      clipBehavior: Clip.antiAlias,
      shape: const _TicketShape(notchFromBottom: _stubHeight),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 140,
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    LeafPattern(eventId: event.id),
                    if (event.imageUrl != null)
                      Image.network(
                        event.imageUrl!,
                        fit: BoxFit.cover,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) =>
                            LeafPattern(eventId: event.id),
                      ),
                  ],
                ),
              ),
            ),
            ColoredBox(
              color: AppTheme.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (date != null)
                      Text(
                        '${date.day} ${_months[date.month - 1]}',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Ligne de découpe du talon.
            Row(
              children: List.generate(
                15,
                (_) => Expanded(
                  child: Container(
                    height: 1.5,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    color: AppTheme.border,
                  ),
                ),
              ),
            ),
            Container(
              // La ligne de découpe (1,5) fait partie du talon.
              height: _stubHeight - 1.5,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(
                event.isPast
                    ? 'Terminé'
                    : event.price == 0
                    ? 'Gratuit'
                    : 'Dès ${formatPrice(event.price)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return event.isPast
        ? ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              .2126,
              .7152,
              .0722,
              0,
              0,
              .2126,
              .7152,
              .0722,
              0,
              0,
              .2126,
              .7152,
              .0722,
              0,
              0,
              0,
              0,
              0,
              1,
              0,
            ]),
            child: card,
          )
        : card;
  }
}

// Contour d'un billet : coins arrondis et une encoche de chaque côté du talon.
class _TicketShape extends ShapeBorder {
  final double notchFromBottom;

  const _TicketShape({required this.notchFromBottom});

  Path _path(Rect rect) {
    final y = rect.bottom - notchFromBottom;
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(18)));
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(rect.left, y), radius: 9))
      ..addOval(Rect.fromCircle(center: Offset(rect.right, y), radius: 9));
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => _path(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      _path(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..color = AppTheme.border,
    );
  }

  @override
  ShapeBorder scale(double t) =>
      _TicketShape(notchFromBottom: notchFromBottom * t);
}
