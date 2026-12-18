// Símbolo do Trilho ("sinal verde"): um "T" cuja haste desce e vira um ✓.
// Desenhado em código a partir de design/logo/trilho-simbolo.svg (viewBox
// 64×64), para não precisar de pacote de SVG. No escuro: barra em giz e ✓
// verde-sinal; no claro: barra quase preta e ✓ verde escuro.
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Só o símbolo, sem fundo.
class TrilhoSymbol extends StatelessWidget {
  const TrilhoSymbol({super.key, this.size = 48, this.barColor, this.checkColor, this.semanticLabel});

  final double size;
  final Color? barColor;
  final Color? checkColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final painter = CustomPaint(
      size: Size.square(size),
      painter: _SymbolPainter(barColor ?? c.text, checkColor ?? c.accent),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: painter);
    return Semantics(label: semanticLabel, image: true, child: painter);
  }
}

/// Ícone do app: símbolo sobre o quadrado arredondado do fundo do tema.
class TrilhoAppIcon extends StatelessWidget {
  const TrilhoAppIcon({super.key, this.size = 96, this.semanticLabel = 'Ícone do Trilho'});
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          // No escuro o ícone fica um tom acima do fundo para não sumir.
          color: dark ? c.surface : c.background,
          borderRadius: BorderRadius.circular(size * 15 / 64),
          border: dark ? null : Border.all(color: c.border),
        ),
        child: TrilhoSymbol(size: size),
      ),
    );
  }
}

class _SymbolPainter extends CustomPainter {
  _SymbolPainter(this.bar, this.check);
  final Color bar;
  final Color check;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64;
    canvas.save();
    canvas.scale(s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(13, 13, 38, 9.5), const Radius.circular(4.75)),
      Paint()..color = bar,
    );
    final path = Path()
      ..moveTo(30, 28.5)
      ..lineTo(30, 48.5)
      ..lineTo(43.5, 38);
    canvas.drawPath(
      path,
      Paint()
        ..color = check
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SymbolPainter old) => old.bar != bar || old.check != check;
}
