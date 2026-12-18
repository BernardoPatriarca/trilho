// Widgets reutilizados por várias telas.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../domain/priority.dart';
import '../../domain/text.dart';
import '../utils/icons.dart';

/// Rótulo de seção dentro das listas: pequeno, em caixa alta e espaçado
/// (o único lugar do app com caixa alta).
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.padding = const EdgeInsets.fromLTRB(4, 20, 4, 8)});
  final String text;
  final Widget? trailing;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(text.toUpperCase(), style: sectionLabelStyle(context))),
          ),
          if (trailing != null)
            Flexible(
              child: Align(alignment: Alignment.centerRight, child: trailing),
            ),
        ],
      ),
    );
  }
}

/// Cartão padrão: superfície chapada, cantos de 20 px (borda só no claro).
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.onTap, this.color});

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Estado vazio discreto: ícone fino apagado, uma frase e, se houver, uma
/// dica do que fazer.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 40, color: c.textFaint, weight: 300),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: c.textSecondary),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: c.textFaint, height: 1.4),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Selo de prioridade: cor + rótulo ("P1 · Urgente"), nunca só a cor.
class PriorityBadge extends StatelessWidget {
  const PriorityBadge(this.priority, {super.key, this.compact = false});
  final Priority priority;

  /// Só "P1" (a cor continua acompanhada do código).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = context.priority(priority);
    final label = compact ? priority.code : '${priority.code} · ${priority.label}';
    return Semantics(
      label: 'Prioridade ${priority.label}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Color.alphaBlend(color.withValues(alpha: 0.16), context.colors.surface),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600, fontFeatures: tabular),
        ),
      ),
    );
  }
}

/// Etiqueta de categoria: bolinha colorida + nome sobre `surfaceHigh`
/// (nunca só a cor). `dense` é a versão da linha de meta dos itens.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.dense = false});
  final Category category;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = hexColor(category.color);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 6 : 8, vertical: dense ? 1.5 : 3),
      decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(7)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: dense ? 6 : 7,
            height: dense ? 6 : 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: dense ? 5 : 6),
          Flexible(
            child: Text(
              category.name,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: dense ? 12 : 13, fontWeight: FontWeight.w500, color: c.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra fina colorida da categoria (lateral dos cartões da agenda).
class CategoryStripe extends StatelessWidget {
  const CategoryStripe({super.key, required this.color, this.height = 36});
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: 3,
    height: height,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1.5)),
  );
}

/// Anel de progresso com texto no meio.
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.value, this.size = 64, this.label, this.semanticsLabel});
  final double value;
  final double size;
  final String? label;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value.clamp(0, 1)),
                duration: shortAnimation,
                builder: (_, v, _) => CircularProgressIndicator(
                  value: v,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  backgroundColor: c.surfaceHighest,
                  color: c.accent,
                ),
              ),
            ),
            if (label != null) Text(label!, style: numberStyle(context, size * 0.25)),
          ],
        ),
      ),
    );
  }
}

/// Texto com os trechos que casam com a busca destacados.
class HighlightText extends StatelessWidget {
  const HighlightText(this.text, this.query, {super.key, this.style, this.maxLines = 2});
  final String text;
  final String query;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final ranges = highlightRanges(text, query);
    final base = style ?? DefaultTextStyle.of(context).style;
    if (ranges.isEmpty) return Text(text, style: base, maxLines: maxLines, overflow: TextOverflow.ellipsis);
    final c = context.colors;
    final spans = <TextSpan>[];
    var i = 0;
    for (final (s, e) in ranges) {
      if (s > i) spans.add(TextSpan(text: text.substring(i, s)));
      spans.add(
        TextSpan(
          text: text.substring(s, e),
          style: TextStyle(backgroundColor: c.accentSoft, color: c.accent, fontWeight: FontWeight.w700),
        ),
      );
      i = e;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));
    return Text.rich(
      TextSpan(style: base, children: spans),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Barra de progresso da checklist com `marcados/total`.
class ChecklistBar extends StatelessWidget {
  const ChecklistBar(this.progress, {super.key});
  final ChecklistProgress progress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Checklist: ${progress.checked} de ${progress.total} itens',
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: progress.fraction, minHeight: 6),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            progress.label,
            style: TextStyle(fontSize: 12, fontFeatures: tabular, color: context.colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Diálogo de confirmação. Retorna true se confirmou.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  String? message,
  String confirmLabel = 'Confirmar',
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: ctx.colors.error, foregroundColor: ctx.colors.onAccent)
              : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Pede um texto (renomear, nome do modelo...). Null se cancelou.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? hint,
  String action = 'Salvar',
}) async {
  final controller = TextEditingController(text: initial);
  final result = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text), child: Text(action)),
      ],
    ),
  );
  // Descarta depois da animação de saída do diálogo.
  Future<void>.delayed(const Duration(milliseconds: 400), controller.dispose);
  return result;
}

void showSnack(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 4),
      action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
    ),
  );
}

/// Mostra carregando / erro / conteúdo de um AsyncValue.
class AsyncView<T> extends StatelessWidget {
  const AsyncView(this.value, {super.key, required this.builder});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => const Center(
        child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()),
      ),
      error: (e, _) => EmptyState(icon: Icons.error_outline, title: 'Algo deu errado', message: '$e'),
      skipLoadingOnReload: true,
      skipLoadingOnRefresh: true,
    );
  }
}

/// Tom dos chips de estado.
enum StatusTone { error, warning, accent, info, neutral }

/// Chip de estado ("1 atrasada", contagens): fundo suave com texto na cor
/// forte. O texto diz o estado; a cor só reforça.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {super.key, this.tone = StatusTone.neutral, this.icon});
  final String label;
  final StatusTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg) = switch (tone) {
      StatusTone.error => (c.errorSoft, c.error),
      StatusTone.warning => (c.warningSoft, c.warning),
      StatusTone.accent => (c.accentSoft, c.accent),
      StatusTone.info => (c.infoSoft, c.info),
      StatusTone.neutral => (c.surfaceHigh, c.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg, fontFeatures: tabular),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão quadrado de 40 px (raio 12, fundo `surfaceHigh`) das ações do
/// cabeçalho. A área de toque continua com 48 px.
class HeaderButton extends StatelessWidget {
  const HeaderButton({super.key, required this.icon, required this.tooltip, required this.onPressed});
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onPressed,
          radius: 24,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: c.surfaceHigh, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: onPressed == null ? c.textFaint : c.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cabeçalho das telas principais: subtítulo pequeno opcional em cima (data,
/// ano) e título 30/600; ações à direita em [HeaderButton]s.
class ScreenHeader extends StatelessWidget implements PreferredSizeWidget {
  const ScreenHeader({super.key, required this.title, this.subtitle, this.actions = const [], this.leading});
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? 68 : 84);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final titleStyle = Theme.of(context).appBarTheme.titleTextStyle;
    return Material(
      color: c.background,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: preferredSize.height,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 12, 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: c.textSecondary),
                        ),
                      Semantics(
                        header: true,
                        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle),
                      ),
                    ],
                  ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grupo de itens dentro de um cartão, separados por divisor de 1 px.
/// Cabeçalho opcional (título + ação/chip à direita).
class TileGroup extends StatelessWidget {
  const TileGroup({
    super.key,
    required this.children,
    this.title,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(16, 6, 16, 6),
    this.dividerIndent = 0,
  });
  final List<Widget> children;
  final String? title;
  final Widget? trailing;
  final EdgeInsets padding;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(title!, style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 16.5)),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: Align(alignment: Alignment.centerRight, child: trailing),
                      ),
                    ],
                  ],
                ),
              ),
            for (final (i, child) in children.indexed) ...[if (i > 0) Divider(height: 1, indent: dividerIndent), child],
          ],
        ),
      ),
    );
  }
}

/// Botão de texto compacto dos cabeçalhos de cartão ("Ver dia", "Mostrar").
final ButtonStyle compactTextButton = TextButton.styleFrom(
  minimumSize: const Size(48, 40),
  padding: const EdgeInsets.symmetric(horizontal: 8),
  textStyle: const TextStyle(fontFamily: bodyFont, fontSize: 13, fontWeight: FontWeight.w600),
);

/// Seção de formulário: cartão com rótulo de seção pequeno e os campos.
class FormSection extends StatelessWidget {
  const FormSection({super.key, this.title, this.trailing, required this.children});
  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, title == null ? 12 : 6, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                SectionTitle(title!, trailing: trailing, padding: const EdgeInsets.fromLTRB(0, 10, 0, 10)),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Caixa de marcar do Trilho (tarefas e itens de checklist): 22 px, raio 7,
/// borda de 2 px; marcada = verde com ✓.
class RoundCheck extends StatelessWidget {
  const RoundCheck({super.key, required this.checked, this.borderColor, this.size = 22});
  final bool checked;
  final Color? borderColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedContainer(
      duration: shortAnimation,
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 7 / 22),
        color: checked ? c.accent : Colors.transparent,
        border: Border.all(color: checked ? c.accent : (borderColor ?? c.borderStrong), width: 2),
      ),
      child: checked ? Icon(Icons.check_rounded, size: size * 16 / 22, color: c.onAccent) : null,
    );
  }
}
