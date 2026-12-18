// Item de evento (listas da Agenda, Hoje e busca), com rótulo de
// acessibilidade completo: "Dentista, hoje das 14:30 às 15:30, categoria Saúde".
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';
import '../data_providers.dart';
import '../providers.dart';
import '../utils/icons.dart';
import 'common.dart';

String relativeDay(DateTime d, DateTime now) {
  final diff = daysBetween(dateOnly(now), d);
  return switch (diff) {
    0 => 'hoje',
    1 => 'amanhã',
    -1 => 'ontem',
    _ => '${weekdayLong[d.weekday]}, ${dayMonth(d)}',
  };
}

String eventTimeLabel(EventOccurrence o) {
  if (o.allDay) {
    return isSameDay(o.start, o.end) ? 'Dia todo' : 'Dia todo · até ${dayMonth(o.end)}';
  }
  final sameDay = isSameDay(o.start, o.end);
  return sameDay ? '${hm(o.start)} – ${hm(o.end)}' : '${hm(o.start)} – ${dayMonth(o.end)} ${hm(o.end)}';
}

String eventSemantics(EventOccurrence o, DateTime now, Category? cat) {
  final day = relativeDay(o.start, now);
  final when = o.allDay ? '$day, dia todo' : '$day das ${hm(o.start)} às ${hm(o.end)}';
  return [
    o.title,
    when,
    if (o.event.location?.isNotEmpty ?? false) 'local ${o.event.location}',
    if (cat != null) 'categoria ${cat.name}',
  ].join(', ');
}

/// Rota de detalhe de uma ocorrência (`/evento/12?data=2026-11-17`).
String occurrenceRoute(EventOccurrence o) => '/evento/${o.event.id}?data=${toIsoDate(o.occurrenceDate)}';

class EventTile extends ConsumerWidget {
  const EventTile(this.occ, {super.key, this.showDate = false, this.highlight});
  final EventOccurrence occ;
  final bool showDate;
  final String? highlight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final now = ref.watch(clockProvider)();
    final cat = ref.watch(categoryMapProvider)[occ.categoryId];
    final color = cat == null ? c.accent : hexColor(cat.color);
    final sameDay = isSameDay(occ.start, occ.end);
    final location = occ.event.location?.trim() ?? '';
    final support = [
      if (showDate) _cap(relativeDay(occ.start, now)),
      if (!occ.allDay && !sameDay) 'até ${dayMonth(occ.end)} ${hm(occ.end)}',
      if (occ.allDay && !sameDay) 'até ${dayMonth(occ.end)}',
      ?cat?.name,
      if (location.isNotEmpty) location,
    ].join(' · ');
    final titleStyle = TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500, height: 1.3, color: c.text);

    return Semantics(
      button: true,
      label: eventSemantics(occ, now, cat),
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => context.push(occurrenceRoute(occ)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: occ.allDay
                          ? [
                              Text(
                                'Dia todo',
                                textAlign: TextAlign.end,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary),
                              ),
                            ]
                          : [
                              Text(hm(occ.start), style: numberStyle(context, 15)),
                              Text(
                                hm(occ.end),
                                style: numberStyle(context, 11.5, color: c.textFaint, weight: FontWeight.w500),
                              ),
                            ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 3,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1.5)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: highlight == null
                                  ? Text(occ.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: titleStyle)
                                  : HighlightText(occ.title, highlight!, style: titleStyle),
                            ),
                            if (occ.event.isRecurring) ...[
                              const SizedBox(width: 6),
                              Icon(Icons.repeat_rounded, size: 14, color: c.textFaint),
                            ],
                          ],
                        ),
                        if (support.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            support,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
