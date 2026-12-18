// Aba Hoje (regra 6.5): cartão de progresso, Agenda (eventos do dia),
// Tarefas (atrasadas, com hora e sem hora), fixadas e concluídas (recolhidas).
// No topo: data por extenso e o título.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/event_tile.dart';
import '../../core/widgets/task_tile.dart';
import '../../domain/dates.dart';
import '../../domain/today.dart';
import '../tasks/task_repository.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showDone = false;

  Future<void> _rescheduleAll() async {
    final c = ref.container;
    final messenger = ScaffoldMessenger.of(context);
    final repo = c.read(taskRepositoryProvider);
    final before = await repo.rescheduleOverdueToToday(c.now());
    notifyDataChanged(c);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          '${before.length} tarefa${before.length == 1 ? '' : 's'} reagendada${before.length == 1 ? '' : 's'} para hoje',
        ),
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            await repo.restoreAll(before);
            notifyDataChanged(c);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final data = ref.watch(todayProvider);
    return Scaffold(
      appBar: ScreenHeader(
        title: 'Hoje',
        subtitle: longDate(now),
        actions: [HeaderButton(icon: Icons.search, tooltip: 'Buscar', onPressed: () => context.push('/busca'))],
      ),
      body: AsyncView(data, builder: (d) => _body(context, d.$1, d.$2, now)),
    );
  }

  Widget _body(BuildContext context, TodayView v, TaskListData data, DateTime now) {
    final c = context.colors;
    final events = [
      for (final e in v.allDayEvents) EventTile(e),
      for (final e in v.timeline)
        if (e.event != null) EventTile(e.event!),
    ];
    final timedTasks = [
      for (final e in v.timeline)
        if (e.task != null) e.task!,
    ];
    final overdue = v.overdue.length;
    final children = <Widget>[
      _Header(view: v, now: now),
      if (v.isEmpty)
        const EmptyState(
          icon: Icons.wb_sunny_outlined,
          title: 'Dia livre',
          message: 'Nada marcado para hoje. Toque em + para adicionar uma tarefa ou um evento.',
        ),
      if (events.isNotEmpty)
        TileGroup(
          title: 'Agenda',
          trailing: TextButton(
            onPressed: () => context.go('/agenda'),
            style: compactTextButton,
            child: const Text('Ver dia'),
          ),
          children: events,
        ),
      if (overdue > 0 || timedTasks.isNotEmpty || v.untimed.isNotEmpty)
        TileGroup(
          title: 'Tarefas',
          trailing: overdue > 0
              ? StatusChip('$overdue atrasada${overdue == 1 ? '' : 's'}', tone: StatusTone.error)
              : null,
          children: [
            if (overdue > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _rescheduleAll,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    textStyle: const TextStyle(fontFamily: bodyFont, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  icon: const Icon(Icons.update, size: 18),
                  label: const Text('Reagendar tudo para hoje'),
                ),
              ),
            for (final t in v.overdue) TaskTile(key: ValueKey('o${t.id}'), task: t, progress: data.progressOf(t)),
            for (final t in timedTasks)
              TaskTile(key: ValueKey('t${t.id}'), task: t, progress: data.progressOf(t), todayContext: true),
            for (final t in v.untimed)
              TaskTile(key: ValueKey('u${t.id}'), task: t, progress: data.progressOf(t), todayContext: true),
          ],
        ),
      if (v.pinned.isNotEmpty)
        TileGroup(
          title: 'Fixadas para hoje',
          children: [
            for (final t in v.pinned) TaskTile(key: ValueKey('p${t.id}'), task: t, progress: data.progressOf(t)),
          ],
        ),
      if (v.completedToday.isNotEmpty)
        TileGroup(
          title: 'Concluídas hoje (${v.completedToday.length})',
          trailing: TextButton(
            onPressed: () => setState(() => _showDone = !_showDone),
            style: compactTextButton,
            child: Text(_showDone ? 'Recolher' : 'Mostrar'),
          ),
          children: [
            AnimatedSize(
              duration: shortAnimation,
              alignment: Alignment.topCenter,
              child: _showDone
                  ? Column(
                      children: [
                        for (final (i, t) in v.completedToday.indexed) ...[
                          if (i > 0) Divider(height: 1, color: c.border),
                          TaskTile(
                            key: ValueKey('d${t.id}'),
                            task: t,
                            progress: data.progressOf(t),
                            swipeActions: false,
                            todayContext: true,
                          ),
                        ],
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
    ];
    return RefreshIndicator(
      onRefresh: () async => ref.dataChanged(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [for (final w in children) Padding(padding: const EdgeInsets.only(bottom: 12), child: w)],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.view, required this.now});
  final TodayView view;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final counter = '${view.doneCount} de ${view.totalCount} concluída${view.totalCount == 1 ? '' : 's'}';
    final next = view.timeline.where((e) => e.event != null && !e.sortKey.isBefore(now)).firstOrNull;
    final events = [
      if (view.eventCount > 0) '${view.eventCount} evento${view.eventCount == 1 ? '' : 's'} hoje',
      if (next != null) 'próximo às ${hm(next.sortKey)}',
    ].join(' · ');
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          ProgressRing(
            value: view.progress,
            label: '${(view.progress * 100).round()}%',
            semanticsLabel: 'Progresso do dia: $counter',
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  counter,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: c.text, fontFeatures: tabular),
                ),
                if (events.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    events,
                    style: TextStyle(fontSize: 13, color: c.textSecondary, fontFeatures: tabular),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
