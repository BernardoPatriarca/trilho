// Adição rápida (regra 6.7): bottom sheet com o campo de texto, chips do que
// foi reconhecido ao vivo (toque no chip para desfazer o reconhecimento),
// seletor Tarefa/Evento e "Mais detalhes" (formulário completo preenchido).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/data_providers.dart';
import '../../core/providers.dart';
import '../../core/utils/icons.dart';
import '../../domain/dates.dart';
import '../../domain/models.dart';
import '../../domain/priority.dart';
import '../../domain/quick_add_parser.dart';
import '../events/event_repository.dart';
import '../tasks/task_repository.dart';

enum QuickAddKind { task, event }

Future<void> showQuickAddSheet(BuildContext context, {QuickAddKind kind = QuickAddKind.task}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => QuickAddSheet(initialKind: kind),
  );
}

class QuickAddSheet extends ConsumerStatefulWidget {
  const QuickAddSheet({super.key, this.initialKind = QuickAddKind.task});
  final QuickAddKind initialKind;

  @override
  ConsumerState<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<QuickAddSheet> {
  final _text = TextEditingController();
  late QuickAddKind _kind = widget.initialKind;

  /// O usuário mexeu no seletor (aí a palavra "evento" não decide sozinha).
  bool _kindTouched = false;
  final Set<String> _ignored = {};
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  QuickAddResult _parse() {
    final cats = (ref.read(categoriesProvider).value ?? const <Category>[]).where((c) => c.active).toList();
    return parseQuickAdd(_text.text, ref.now(), categories: cats, ignored: _ignored);
  }

  QuickAddKind _effectiveKind(QuickAddResult r) => _kindTouched ? _kind : (r.isEvent ? QuickAddKind.event : _kind);

  (TaskDraft?, EventDraft?) _drafts(QuickAddResult r) {
    final now = ref.now();
    if (_effectiveKind(r) == QuickAddKind.task) {
      return (
        TaskDraft(
          task: Task(
            title: r.title,
            dueDate: r.date,
            dueMinutes: r.minutes,
            estimateMin: r.durationMin,
            priority: r.priority ?? 4,
            categoryId: r.categoryId,
            createdAt: now,
            updatedAt: now,
          ),
          tagNames: r.tags,
          rule: r.rule,
        ),
        null,
      );
    }
    final day = r.date ?? dateOnly(now);
    final allDay = r.minutes == null;
    final start = allDay ? day : atMinutes(day, r.minutes!);
    return (
      null,
      EventDraft(
        event: Event(
          title: r.title,
          start: start,
          end: allDay ? day : start.add(Duration(minutes: r.durationMin ?? 60)),
          allDay: allDay,
          categoryId: r.categoryId,
          createdAt: now,
          updatedAt: now,
        ),
        tagNames: r.tags,
        rule: r.rule,
      ),
    );
  }

  Future<void> _save() async {
    final r = _parse();
    if (r.title.trim().isEmpty) {
      setState(() => _error = 'Escreva o que é (o título fica com o que sobra).');
      return;
    }
    setState(() => _saving = true);
    final (task, event) = _drafts(r);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    try {
      String route;
      String label;
      if (task != null) {
        final id = await ref.read(taskRepositoryProvider).save(task, now: ref.now());
        route = '/tarefa/$id';
        label = 'Tarefa criada';
      } else {
        final cfg = await ref.read(configProvider.future);
        final id = await ref
            .read(eventRepositoryProvider)
            .save(event!, now: ref.now(), defaultReminderMin: cfg.defaultEventReminder);
        route = '/evento/$id';
        label = 'Evento criado';
      }
      ref.dataChanged();
      if (!mounted) return;
      Navigator.pop(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('$label: ${r.title}'),
          action: SnackBarAction(label: 'Abrir', onPressed: () => router.push(route)),
        ),
      );
    } on ValidationException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _moreDetails() {
    final r = _parse();
    final (task, event) = _drafts(r);
    final router = GoRouter.of(context);
    Navigator.pop(context);
    if (task != null) {
      router.push('/tarefa/nova', extra: task);
    } else {
      router.push('/evento/novo', extra: event);
    }
  }

  IconData _icon(TokenKind k) => switch (k) {
    TokenKind.date => Icons.event_outlined,
    TokenKind.time => Icons.schedule,
    TokenKind.duration => Icons.timelapse,
    TokenKind.recurrence => Icons.repeat,
    TokenKind.category => Icons.folder_outlined,
    TokenKind.tag => Icons.tag,
    TokenKind.priority => Icons.flag_outlined,
    TokenKind.event => Icons.event_available_outlined,
  };

  /// Chip do que foi reconhecido: data/hora em verde suave, categoria com a
  /// bolinha da cor, prioridade na cor dela (sempre com o texto).
  Widget _tokenChip(BuildContext context, RecognizedToken t, QuickAddResult r, Map<int, Category> cats) {
    final c = context.colors;
    final (Color bg, Color fg, Widget avatar) = switch (t.kind) {
      TokenKind.date ||
      TokenKind.time ||
      TokenKind.duration ||
      TokenKind.recurrence => (c.accentSoft, c.accent, Icon(_icon(t.kind), size: 15, color: c.accent)),
      TokenKind.category => (
        c.surfaceHigh,
        c.text,
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: hexColor(cats[r.categoryId]?.color, c.textFaint), shape: BoxShape.circle),
        ),
      ),
      TokenKind.priority => () {
        final pc = context.priority(Priority.fromValue(r.priority ?? 4));
        return (
          Color.alphaBlend(pc.withValues(alpha: 0.16), c.surface),
          pc,
          Icon(Icons.flag_outlined, size: 15, color: pc) as Widget,
        );
      }(),
      _ => (c.surfaceHigh, c.text, Icon(_icon(t.kind), size: 15, color: c.textSecondary)),
    };
    return InputChip(
      key: Key('chip-${t.kind.name}'),
      avatar: avatar,
      label: Text(t.label),
      labelStyle: TextStyle(fontFamily: bodyFont, fontSize: 13, fontWeight: FontWeight.w600, color: fg),
      backgroundColor: bg,
      color: WidgetStatePropertyAll(bg),
      deleteIconColor: fg,
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      onDeleted: () => setState(() => _ignored.add(t.raw)),
      deleteButtonTooltipMessage: 'Não reconhecer "${t.raw}"',
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    ref.watch(categoriesProvider);
    final r = _parse();
    final kind = _effectiveKind(r);
    final cats = ref.watch(categoryMapProvider);
    final accentBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: c.accent, width: 1.5),
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Adição rápida', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 14),
            TextField(
              key: const Key('quickAddField'),
              controller: _text,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              style: TextStyle(fontSize: 16, color: c.text),
              decoration: InputDecoration(
                hintText: 'Mercado amanhã 18h #casa !2 @compras',
                errorText: _error,
                fillColor: c.surface,
                enabledBorder: accentBorder,
                focusedBorder: accentBorder,
              ),
              onChanged: (_) => setState(() {
                _error = null;
                // Chips removidos que sumiram do texto deixam de valer.
                _ignored.removeWhere((raw) => !_text.text.contains(raw));
              }),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 10),
            AnimatedSize(
              duration: shortAnimation,
              alignment: Alignment.topLeft,
              child: r.tokens.isEmpty && _ignored.isEmpty
                  ? Text(
                      'Reconhece datas, horas, "toda segunda", @categoria, #tag e !1 a !4.',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    )
                  : Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in r.tokens) _tokenChip(context, t, r, cats),
                        for (final raw in _ignored)
                          ActionChip(
                            avatar: Icon(Icons.undo, size: 16, color: c.textSecondary),
                            label: Text('"$raw" no título'),
                            onPressed: () => setState(() => _ignored.remove(raw)),
                          ),
                      ],
                    ),
            ),
            if (r.title.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Título: ',
                      style: TextStyle(color: c.textSecondary),
                    ),
                    TextSpan(
                      text: r.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            SegmentedButton<QuickAddKind>(
              showSelectedIcon: false,
              // Dentro da folha (que já é `surface`), o trilho usa o fundo.
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith(
                  (s) => s.contains(WidgetState.selected) ? c.surfaceHighest : c.background,
                ),
                side: WidgetStatePropertyAll(BorderSide(color: c.background, width: 3)),
              ),
              segments: const [
                ButtonSegment(value: QuickAddKind.task, label: Text('Tarefa')),
                ButtonSegment(value: QuickAddKind.event, label: Text('Evento')),
              ],
              selected: {kind},
              onSelectionChanged: (s) => setState(() {
                _kind = s.first;
                _kindTouched = true;
              }),
            ),
            if (kind == QuickAddKind.event)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  r.minutes == null
                      ? 'Sem horário: evento de dia inteiro.'
                      : 'Evento de ${durationLabel(r.durationMin ?? 60)}.',
                  style: TextStyle(fontSize: 12, color: c.textSecondary),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: _moreDetails, child: const Text('Mais detalhes')),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    key: const Key('quickAddSave'),
                    onPressed: _saving ? null : _save,
                    child: const Text('Adicionar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
