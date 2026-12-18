# Trilho · nova identidade visual

Redesign do Trilho **sem mudar nenhuma funcionalidade**. Terceiro irmão da família (Lastro: ouro e grafite; Fôlego: ar e brasa). Este é o **sinal verde**: o “siga” da ferrovia, o dia no trilho, tarefa feita.

- Sai: azul-lavanda `#8FA8FF`, trilho em perspectiva, Oswald + Rubik, títulos em CAIXA ALTA.
- Entra: verde `#7FD89B` (escuro) / `#1F7A4A` (claro), fundo noite `#0F1211` e papel `#F4F2EC`, Space Grotesk + Instrument Sans, títulos em caixa normal.

## Pastas

| Pasta | O que tem |
|---|---|
| `logo/` | Ícone (escuro e claro), símbolo (colorido, claro, mono), nome e assinatura em SVG |
| `app-icon/` | Mesmos nomes de `assets/branding/`: `icon.png`, `icon.svg`, `icon_foreground.png`, `icon_monochrome.png`, `preview_icon.png`, `splash.png`, `splash_android12.png` |
| `fonts/` | Space Grotesk (500/600/700) e Instrument Sans (400–700) em TTF + licenças OFL |
| `tokens/trilho_colors.dart` | Paleta escura e clara, cores de prioridade, 10 cores de categoria e nomes das fontes |
| `mockups/` | `marca.html` (guia da marca) e `telas.html` (8 telas, escuro e claro); capturas em `mockups/screenshots/` |
| `prompt-claude-code.md` | Pedido em etapas para o Claude Code |

## O símbolo

Um “T” cuja haste desce e vira um ✓ verde: o trilho que leva a tarefa até o fim. Barra em giz `#EEF2EE`, ✓ em `#7FD89B`, sobre `#0F1211`. No tema claro: barra `#141816`, ✓ `#1F7A4A`.

## Regras rápidas

- Verde é ação, seleção e “feito”. Coral `#F27272` = atrasada / prioridade 1; âmbar `#F2B65A` = prioridade 2; azul `#8DB4F0` = prioridade 3; sem prioridade = borda neutra.
- Cards sem borda, contraste pela superfície; raio 18–20; muito respiro.
- Números, horários e datas em Space Grotesk; texto em Instrument Sans.
- Nada depende só de cor: atrasada também diz “Ontem”, prioridade aparece no detalhe.
- Sem degradê, sem neon, sem lavanda.

## Cores de categoria

Quem usa as cores antigas do seed (`#5B8DEF`, `#A97CF8`, `#E0A43A`, `#3FB8A9`, `#F0637A`, `#4CB86A`, `#F08A3C`) passa para as novas por uma migration (ver Etapa 2 do prompt). Cores escolhidas à mão ficam como estão.
