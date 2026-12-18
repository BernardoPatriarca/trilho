// Paleta do Trilho — identidade "sinal verde" (ver design/README.md).
//
// Cópia de design/tokens/trilho_colors.dart: é a fonte dos valores de
// TrilhoColors.dark/.light (lib/app/theme.dart). O verde é o sinal de "siga": ação principal,
// seleção e tarefa concluída. Atenção/atraso usam âmbar e coral; prioridades
// e categorias têm paletas próprias, abaixo.

import 'package:material_ui/material_ui.dart';

abstract final class PaletaTrilho {
  // ---- Escuro (padrão)
  static const escuro = (
    background: Color(0xFF0F1211),
    surface: Color(0xFF171B19),
    surfaceHigh: Color(0xFF202522),
    surfaceHighest: Color(0xFF2A302C),
    border: Color(0xFF2A302C),
    borderStrong: Color(0xFF39413C),
    text: Color(0xFFEEF2EE),
    textSecondary: Color(0xFF9AA59E),
    textFaint: Color(0xFF626C66),
    accent: Color(0xFF7FD89B),
    accentStrong: Color(0xFFA6E6B9),
    accentSoft: Color(0xFF17261C),
    onAccent: Color(0xFF0F1211),
    warning: Color(0xFFF2B65A),
    warningSoft: Color(0xFF2B2213),
    error: Color(0xFFF27272),
    errorSoft: Color(0xFF2C1716),
    info: Color(0xFF8DB4F0),
    infoSoft: Color(0xFF17212F),
  );

  // ---- Claro
  static const claro = (
    background: Color(0xFFF4F2EC),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFECE9E1),
    surfaceHighest: Color(0xFFE2DED4),
    border: Color(0xFFDEDAD0),
    borderStrong: Color(0xFFC9C4B8),
    text: Color(0xFF141816),
    textSecondary: Color(0xFF59625C),
    textFaint: Color(0xFF8E968F),
    accent: Color(0xFF1F7A4A),
    accentStrong: Color(0xFF175F39),
    accentSoft: Color(0xFFE1F0E5),
    onAccent: Color(0xFFFFFFFF),
    warning: Color(0xFFA6620A),
    warningSoft: Color(0xFFF8EBD7),
    error: Color(0xFFC2403D),
    errorSoft: Color(0xFFF8E3E2),
    info: Color(0xFF2F66B8),
    infoSoft: Color(0xFFE3ECF8),
  );

  /// Prioridades (1 = urgente … 4 = sem prioridade). Escuro / claro.
  static const prioridadeEscuro = [Color(0xFFF27272), Color(0xFFF2B65A), Color(0xFF8DB4F0), Color(0xFF626C66)];
  static const prioridadeClaro = [Color(0xFFC2403D), Color(0xFFA6620A), Color(0xFF2F66B8), Color(0xFF8E968F)];

  /// Cores de categoria/agenda, nesta ordem. Funcionam nos dois temas
  /// (o texto sobre elas é sempre escuro no escuro e o chip usa a cor a 16% no claro).
  static const categorias = <Color>[
    Color(0xFF7FD89B), // verde-sinal
    Color(0xFF8DB4F0), // azul
    Color(0xFFF2B65A), // âmbar
    Color(0xFFE79AC0), // rosa
    Color(0xFFB7A3EE), // lavanda
    Color(0xFF6FCBD1), // água
    Color(0xFFE8906B), // terracota
    Color(0xFFC9D36A), // oliva
    Color(0xFFB4A18A), // areia
    Color(0xFF9AA59E), // cinza
  ];
}

const headingFont = 'SpaceGrotesk';
const bodyFont = 'InstrumentSans';
