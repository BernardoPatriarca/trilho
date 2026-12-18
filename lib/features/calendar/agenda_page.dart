// Aba Agenda: visões Mês, Semana, Dia e Lista. Botão "Hoje", deslizar para
// mudar de período e "Mostrar tarefas no calendário".
// O table_calendar ainda usa o Material antigo (flutter/material.dart), que no
// Flutter 3.50 é uma árvore separada do material_ui: o calendário precisa de
// um Material dessa biblioteca acima dele para os toques (InkWell) do cabeçalho.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart' hide isSameDay;

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/format.dart';
import '../../core/utils/icons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/event_tile.dart';
import '../../core/widgets/task_tile.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';
import '../settings/config_repository.dart';
import '../tasks/tasks_page.dart';
import 'time_grid.dart';

enum AgendaView {
  mes('Mês'),
  semana('Semana'),
  dia('Dia'),
  lista('Lista');

  const AgendaView(this.label);
  final String label;
}

class AgendaPage extends ConsumerStatefulWidget {
  const AgendaPage({super.key});

  @override
  ConsumerState<AgendaPage> createState() => _AgendaPageState();
}

class _AgendaPageState extends ConsumerState<AgendaPage> {
  AgendaView _view = AgendaView.mes;
  late DateTime _focused;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _focused = dateOnly(ref.read(clockProvider)());
    _selected = _focused;
  }

  void _goToday() {
    final t = dateOnly(ref.read(clockProvider)());
    setState(() {
      _focused = t;
      _selected = t;
    });
  }

  void _shift(int dir) {
    setState(() {
      switch (_view) {
        case AgendaView.mes:
          _focused = DateTime(_focused.year, _focused.month + dir, 1);
        case AgendaView.semana:
          _focused = addDays(_focused, 7 * dir);
        case AgendaView.dia:
          _focused = addDays(_focused, dir);
        case AgendaView.lista:
          _focused = addDays(_focused, 60 * dir);
      }
      _selected = _focused;
    });
  }

  Future<void> _toggleTasks(bool show) async {
    await ref.read(configRepositoryProvider).set(ConfigRepository.showTasksInCalendar, show ? '1' : '0');
    ref.dataChanged();
  }

  void _createAt(DateTime start) => context.push('/evento/novo', extra: start);

  /// Subtítulo e título do cabeçalho de cada visão (ano + mês no Mês).
  (String, String) _headerTexts() {
    switch (_view) {
      case AgendaView.mes:
        return ('${_focused.year}', _capitalize(DateFormat('MMMM', 'pt_BR').format(_focused)));
      case AgendaView.semana:
        final mondayFirst = ref.read(configProvider).value?.mondayFirst ?? true;
        final first = startOfWeek(_focused, mondayFirst: mondayFirst);
        return ('${dayMonth(first)} – ${dayMonth(addDays(first, 6))}', 'Semana');
      case AgendaView.dia:
        return (longDate(_focused), 'Dia');
      case AgendaView.lista:
        return ('${dayMonthYear(_focused)} a ${dayMonthYear(addDays(_focused, 59))}', 'Lista');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = ref.watch(configProvider).value;
    final showTasks = cfg?.showTasksInCalendar ?? true;
    final mondayFirst = cfg?.mondayFirst ?? true;
    final now = ref.watch(clockProvider)();

    final (subtitle, title) = _headerTexts();
    final (prevTip, nextTip) = switch (_view) {
      AgendaView.mes => ('Mês anterior', 'Próximo mês'),
      AgendaView.semana => ('Semana anterior', 'Próxima semana'),
      AgendaView.dia => ('Dia anterior', 'Próximo dia'),
      AgendaView.lista => ('Período anterior', 'Próximo período'),
    };

    return Scaffold(
      appBar: ScreenHeader(
        title: title,
        subtitle: subtitle,
        actions: [
          TextButton(onPressed: _goToday, style: compactTextButton, child: const Text('Hoje')),
          HeaderButton(
            tooltip: showTasks ? 'Esconder tarefas do calendário' : 'Mostrar tarefas no calendário',
            icon: showTasks ? Icons.checklist : Icons.checklist_outlined,
            onPressed: () => _toggleTasks(!showTasks),
          ),
          HeaderButton(icon: Icons.chevron_left, tooltip: prevTip, onPressed: () => _shift(-1)),
          HeaderButton(icon: Icons.chevron_right, tooltip: nextTip, onPressed: () => _shift(1)),
        ],
      ),
      body: Column(
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 4, 16, 8), child: SearchLauncher()),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<AgendaView>(
                showSelectedIcon: false,
                segments: [for (final v in AgendaView.values) ButtonSegment(value: v, label: Text(v.label))],
                selected: {_view},
                onSelectionChanged: (s) => setState(() {
                  _view = s.first;
                  _focused = _selected;
                }),
              ),
            ),
          ),
          Expanded(
            child: switch (_view) {
              AgendaView.mes => _month(context, now, showTasks, mondayFirst),
              AgendaView.semana => _grid(context, now, showTasks, mondayFirst, week: true),
              AgendaView.dia => _grid(context, now, showTasks, mondayFirst, week: false),
              AgendaView.lista => _list(context, now, showTasks),
            },
          ),
        ],
      ),
    );
  }

  List<Task> _tasksIn(List<Task> all, DateTime from, DateTime to) => all
      .where(
        (t) =>
            t.dueDate != null &&
            !t.dueDate!.isBefore(from) &&
            !t.dueDate!.isAfter(to) &&
            t.status != TaskStatus.cancelada,
      )
      .toList();

  // ----------------------------------------------------------------- mês

  Widget _month(BuildContext context, DateTime now, bool showTasks, bool mondayFirst) {
    final c = context.colors;
    final gridStart = startOfWeek(startOfMonth(_focused), mondayFirst: mondayFirst);
    final gridEnd = addDays(gridStart, 41);
    final events = ref.watch(occurrencesProvider((gridStart, gridEnd)));
    final tasks = showTasks ? (ref.watch(taskListProvider).value?.tasks ?? const <Task>[]) : const <Task>[];
    final cats = ref.watch(categoryMapProvider);
    final occ = events.value ?? const <EventOccurrence>[];
    final monthTasks = _tasksIn(tasks, gridStart, gridEnd);

    List<Object> itemsOn(DateTime d) => [
      ...occ.where((e) => e.occursOn(d)),
      ...monthTasks.where((t) => isSameDay(t.dueDate!, d)),
    ];

    final dayItems = itemsOn(_selected);
    final dayEvents = dayItems.whereType<EventOccurrence>().toList();
    final dayTasks = dayItems.whereType<Task>().toList();

    Widget cell(DateTime day, {bool outside = false, bool selected = false}) {
      final today = isSameDay(day, now);
      final Color? bg = today ? c.accent : (selected ? c.surfaceHigh : null);
      final fg = today ? c.onAccent : (outside ? c.textFaint : c.text);
      return Center(
        child: Container(
          width: 36,
          height: 36,
          margin: const EdgeInsets.only(bottom: 8),
          alignment: Alignment.center,
          decoration: bg == null ? null : BoxDecoration(color: bg, shape: BoxShape.circle),
          child: Text(
            '${day.day}',
            style: numberStyle(context, 15, color: fg, weight: today || selected ? FontWeight.w700 : FontWeight.w500),
          ),
        ),
      );
    }

    final counts = [
      if (dayEvents.isNotEmpty) '${dayEvents.length} evento${dayEvents.length == 1 ? '' : 's'}',
      if (dayTasks.isNotEmpty) '${dayTasks.length} tarefa${dayTasks.length == 1 ? '' : 's'}',
    ].join(' · ');
    final progress = ref.watch(taskListProvider).value;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 4),
            child: legacy.Material(
              type: legacy.MaterialType.transparency,
              child: TableCalendar<Object>(
                locale: 'pt_BR',
                firstDay: DateTime(2000),
                lastDay: DateTime(2100, 12, 31),
                focusedDay: _focused,
                currentDay: now,
                headerVisible: false,
                selectedDayPredicate: (d) => isSameDay(d, _selected),
                startingDayOfWeek: mondayFirst ? StartingDayOfWeek.monday : StartingDayOfWeek.sunday,
                availableCalendarFormats: const {CalendarFormat.month: 'Mês'},
                availableGestures: AvailableGestures.horizontalSwipe,
                eventLoader: itemsOn,
                rowHeight: 50,
                daysOfWeekHeight: 26,
                daysOfWeekStyle: DaysOfWeekStyle(
                  weekdayStyle: TextStyle(fontFamily: bodyFont, fontSize: 12, color: c.textFaint),
                  weekendStyle: TextStyle(fontFamily: bodyFont, fontSize: 12, color: c.textFaint),
                  dowTextFormatter: (d, _) => weekdayShort[d.weekday][0].toUpperCase(),
                ),
                calendarStyle: const CalendarStyle(outsideDaysVisible: true, markersMaxCount: 3),
                calendarBuilders: CalendarBuilders<Object>(
                  defaultBuilder: (context, day, _) => cell(day),
                  outsideBuilder: (context, day, _) => cell(day, outside: true),
                  todayBuilder: (context, day, _) => cell(day),
                  selectedBuilder: (context, day, _) => cell(day, selected: true),
                  dowBuilder: (context, day) => Semantics(
                    label: weekdayLong[day.weekday],
                    excludeSemantics: true,
                    child: Center(
                      child: Text(
                        weekdayShort[day.weekday][0].toUpperCase(),
                        style: TextStyle(fontFamily: bodyFont, fontSize: 12, color: c.textFaint),
                      ),
                    ),
                  ),
                  markerBuilder: (context, day, items) {
                    if (items.isEmpty) return null;
                    Color colorOf(Object i) {
                      final id = i is EventOccurrence ? i.categoryId : (i as Task).categoryId;
                      return hexColor(cats[id]?.color, c.textFaint);
                    }

                    return Positioned(
                      bottom: 5,
                      child: Semantics(
                        label: '${items.length} ite${items.length == 1 ? 'm' : 'ns'}',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final i in items.take(3))
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(color: colorOf(i), shape: BoxShape.circle),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                onDaySelected: (sel, foc) => setState(() {
                  _selected = dateOnly(sel);
                  _focused = dateOnly(foc);
                }),
                onPageChanged: (foc) => setState(() => _focused = dateOnly(foc)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (dayEvents.isEmpty && dayTasks.isEmpty)
          AppCard(
            onTap: () => _createAt(atMinutes(_selected, 9 * 60)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_dayTitle(_selected), style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 16.5)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.event_available_outlined, size: 20, color: c.textFaint),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Nada neste dia. Toque para criar um evento.',
                        style: TextStyle(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          TileGroup(
            title: _dayTitle(_selected),
            trailing: Text(
              counts,
              style: TextStyle(fontSize: 12.5, color: c.textSecondary, fontFeatures: tabular),
            ),
            children: [
              for (final e in dayEvents) EventTile(e),
              for (final t in dayTasks) TaskTile(task: t, progress: progress?.progressOf(t) ?? ChecklistProgress.empty),
            ],
          ),
      ],
    );
  }

  /// "Terça, 17" (cabeçalho do cartão do dia).
  String _dayTitle(DateTime d) => '${_capitalize(weekdayLong[d.weekday])}, ${d.day}';

  // ----------------------------------------------------------- semana/dia

  Widget _grid(BuildContext context, DateTime now, bool showTasks, bool mondayFirst, {required bool week}) {
    final c = context.colors;
    final first = week ? startOfWeek(_focused, mondayFirst: mondayFirst) : _focused;
    final days = [for (var i = 0; i < (week ? 7 : 1); i++) addDays(first, i)];
    final events = ref.watch(occurrencesProvider((days.first, days.last)));
    final tasks = showTasks
        ? _tasksIn(ref.watch(taskListProvider).value?.tasks ?? const [], days.first, days.last)
        : const <Task>[];

    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < 250) return;
        _shift(v < 0 ? 1 : -1);
      },
      child: Column(
        children: [
          if (!week)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'Toque e segure num horário vazio para criar um evento.',
                style: TextStyle(fontSize: 12, color: c.textFaint),
              ),
            ),
          Expanded(
            child: AsyncView(
              events,
              builder: (occ) => TimeGrid(
                key: ValueKey('${days.first}-${days.length}'),
                days: days,
                events: occ,
                tasks: tasks,
                now: now,
                onCreateAt: _createAt,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------------- lista

  Widget _list(BuildContext context, DateTime now, bool showTasks) {
    final from = _focused;
    final to = addDays(from, 59);
    final events = ref.watch(occurrencesProvider((from, to)));
    final data = ref.watch(taskListProvider).value;
    final tasks = showTasks
        ? _tasksIn(data?.tasks ?? const [], from, to).where((t) => t.isPending).toList()
        : const <Task>[];
    return AsyncView(
      events,
      builder: (occ) {
        final days = <DateTime>[];
        for (var i = 0; i < 60; i++) {
          final d = addDays(from, i);
          if (occ.any((e) => e.occursOn(d)) || tasks.any((t) => isSameDay(t.dueDate!, d))) days.add(d);
        }
        if (days.isEmpty) {
          return ListView(
            children: const [
              EmptyState(
                icon: Icons.event_note_outlined,
                title: 'Nada nos próximos 60 dias',
                message: 'Toque em + para criar um evento.',
              ),
            ],
          );
        }
        return GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 400) _shift(v < 0 ? 1 : -1);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              for (final d in days) ...[
                SectionTitle(relativeDay(d, now) == 'hoje' ? 'Hoje · ${longDate(d)}' : longDate(d)),
                TileGroup(
                  children: [
                    for (final e in occ.where((e) => e.occursOn(d))) EventTile(e),
                    for (final t in tasks.where((t) => isSameDay(t.dueDate!, d)))
                      TaskTile(task: t, progress: data?.progressOf(t) ?? ChecklistProgress.empty, showDue: false),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
