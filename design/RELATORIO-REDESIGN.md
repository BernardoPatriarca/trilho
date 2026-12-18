# Relatório do redesign "sinal verde" (Trilho 1.1.0)

Branch **`redesign`**, criada a partir da `master`, com um commit por etapa.
Em todas as etapas, `flutter analyze` terminou sem erros nem avisos e
`flutter test` passou (178 testes, inclusive os de tela estreita de 320 dp e
o teste novo da migration).

Capturas de todas as telas, nos dois temas, geradas pelo próprio app nos
testes: [`capturas-1.1.0/escuro`](capturas-1.1.0/escuro) e
[`capturas-1.1.0/claro`](capturas-1.1.0/claro).

## O que foi feito

### Etapa 0: repositório
- `master` local criada a partir de `origin/master` (em `42227b8`, versão 1.0.1).
- Commit da pasta `design/` na `master` e push.
- `master` virou a branch padrão no GitHub (`gh repo edit`).
- Branch `ccr-00358467-63tpae` apagada no GitHub e localmente. As tags
  `v1.0.0-build.6` e `v1.0.1-build.7` continuam lá.

### Etapa 1: marca, ícone, splash e fontes (`8153eb1`)
- `assets/branding/` trocado pelos arquivos de `design/app-icon/`. Ícone
  adaptativo, ícone temático e splash (inclusive o do Android 12+) regerados
  com fundo `#0F1211`.
- Oswald e Rubik saíram; entraram Space Grotesk (500/600/700) e Instrument
  Sans (400–700), com as licenças.
- O símbolo novo é desenhado em código (`lib/core/widgets/brand.dart`), sem
  pacote de SVG. Aparece no PIN, nas boas-vindas do onboarding e no Sobre.

### Etapa 2: tema e cores de categoria (`66f004f`)
- `TrilhoColors` com os tokens novos e os campos novos (`surfaceHighest`,
  `borderStrong`, `textFaint`, `accentStrong`, `accentSoft`, `warningSoft`,
  `errorSoft`, `info`, `infoSoft`). `success` é igual a `accent`. Os tokens
  ficam em `lib/app/trilho_colors.dart` (cópia de `design/tokens/`).
- `ColorScheme` e os temas de todos os componentes foram reescritos conforme
  o pedido.
- Prioridade em coral, âmbar, azul ou neutro, com tons próprios no tema claro.
- Paleta de categorias nova. O seed usa as cores novas. A **migration v2**
  (`schemaVersion` 1 → 2, sem mexer na v1) só faz
  `UPDATE categoria SET cor = nova WHERE UPPER(cor) = antiga` nas 7 cores
  antigas do seed. Um teste confirma que um banco v1 passa para v2 mantendo
  tarefas, eventos e categorias e sem tocar numa cor escolhida à mão.
- Títulos em caixa normal. A caixa alta ficou só nos rótulos pequenos de
  seção.

### Etapa 3: componentes (`1ac08a3`)
- `ScreenHeader`: subtítulo opcional + título 30/600, com ações em
  `HeaderButton`s quadrados de 40 px.
- `TaskTile`: caixa de 22 px com raio 7 na cor da prioridade, meta em 12,5
  ("Ontem" em coral, etiqueta da categoria, "2/6", recorrência). O item não
  tem fundo próprio: fica dentro de cartões com divisores (`TileGroup`).
- `EventTile`: horário de início e fim em coluna, barra de 3 px na cor da
  categoria, título e linha de apoio.
- Novos `StatusChip` e `RoundCheck`. O anel de progresso usa o trilho
  `surfaceHighest`. O estado vazio ficou discreto. A barra de navegação ganhou
  borda superior.

### Etapa 4: Hoje (`cb9a30e`)
- Data por extenso em cima, título "Hoje" e busca. Cartão de progresso com o
  anel, "x de y concluídas" e "n eventos hoje · próximo às hh:mm".
- Cartão Agenda com os eventos do dia e "Ver dia". Cartão Tarefas com o chip
  "n atrasada(s)", "Reagendar tudo para hoje", as atrasadas, as tarefas com
  hora e as sem hora. Fixadas e concluídas (recolhíveis) também em cartões.

### Etapa 5: Agenda (`1a00439`)
- Cabeçalho com ano e mês (ou o período), "Hoje", o botão de tarefas no
  calendário e as setas em botões quadrados.
- Mês em cartão: hoje em círculo verde, dia selecionado em `surfaceHigh`, até
  3 bolinhas de 4 px por dia. Abaixo, o cartão do dia com a contagem.
- Semana e Dia: blocos com a cor da categoria a 16% e borda esquerda de 3 px,
  linha do agora em coral e eventos de dia inteiro acima.
- Lista agrupada por dia, em cartões.

### Etapa 6: Tarefas, formulários e adição rápida (`d802137`)
- Filtros em chips com contagem ("Todas · 4"), grupos com rótulo e cartões.
- Formulários de tarefa e evento com as seções em cartões. A checklist usa a
  mesma caixa do `TaskTile`.
- Adição rápida: campo com borda verde e chips coloridos por tipo (data e
  hora em verde suave, categoria com bolinha, prioridade na cor dela).
  Tarefa/Evento em `SegmentedButton`; "Mais detalhes" e "Adicionar" lado a
  lado.

### Etapa 7: Estatísticas e o resto (`5e034c5`)
- Total grande (44/600) com a unidade menor, seta de variação e o texto
  comparativo de sempre. Barras arredondadas (anteriores em verde suave,
  atual em verde). Tiles em 2 colunas. Mapa de calor com 4 tons de verde.
- Mais em grupos com divisores; resultados da busca em cartões. As demais
  telas (Categorias, Tags, Modelos, Notificações, Resumo, Preferências,
  Backup, PIN, Sobre, onboarding) herdam o tema e os componentes novos.
- Ícone das notificações trocado pelo símbolo novo (era o trilho em
  perspectiva). A cor da notificação passou de lavanda para o verde escuro.

### Etapa 8: fechamento (`9c508a4`)
- Versão **1.1.0+3**. O "Sobre" e o "Mais" mostram 1.1.0.
- README (identidade, fontes, tokens, comandos de ícone, splash e capturas) e
  LEIAME-RELEASE atualizados.
- APK de release gerado aqui: pacote `com.bernardopatriarca.trilho`,
  versionCode 3, sem permissão INTERNET, assinado com a chave de teste do
  repositório, que é a mesma que o `apk.yml` usa quando não há secrets. O
  workflow não mudou.

## Cores fixas que sobraram fora dos tokens (e por quê)
- `theme.dart`: `onError` branco no claro (texto sobre o coral escuro), e
  `shadow`/`scrim` pretos, que são o padrão do Material.
- `icons.dart`: o padrão de `hexColor` é `Color(0xFF9AA59E)`, o cinza da paleta
  de categorias. Precisa ser `const` por ser valor padrão de parâmetro.
- O resto vem de `TrilhoColors`/`PaletaTrilho` ou das cores das categorias.

## Pendências e decisões que você deve conhecer
- **Não rodei no emulador nem no celular**: não havia aparelho nem emulador
  disponível. A comparação com os mockups foi feita pelas capturas geradas nos
  testes (`test/screens`), nos dois temas.
- **Destaque no texto da adição rápida**: o parser não devolve as posições
  dos trechos reconhecidos, então o texto não é colorido; só os chips
  aparecem (como o pedido previa). O parser não foi alterado.
- **"Ver dia"** (Hoje) abre a aba Agenda no dia de hoje, na visão em que ela
  estiver. Abrir direto na visão Dia exigiria mudar rota ou provider.
- **Linha do tempo da tela Hoje**: eventos e tarefas com hora deixaram de vir
  intercalados. Os eventos ficam no cartão Agenda e as tarefas (com a hora) no
  cartão Tarefas, como no mockup. Os itens são os mesmos.
- **Prioridade no item da lista**: o selo "P1" saiu do item, como no mockup.
  A prioridade aparece pela cor da caixa, pelo detalhe da tarefa e pelo rótulo
  de acessibilidade.
- **Backup antigo**: importar um backup feito na 1.0.x traz as cores antigas
  das categorias (a migration só roda na atualização do banco). Corrigir isso
  exigiria mexer no backup, então ficou de fora.
- **Ícones de categoria no tema claro**: as cores de categoria são claras e,
  em ícone sobre fundo branco, ficam com pouco contraste. O nome sempre
  acompanha, então nada depende só da cor.
- **Teste de desempenho instável**: "2.000 eventos expandem rápido" (limite
  de 300 ms) falha às vezes quando a suíte roda em paralelo nesta máquina. O
  mesmo acontece na `master`. Com `flutter test -j 1` tudo passa. Não mexi no
  teste.
- **CI**: o push da `redesign` dispara o `apk.yml`, que publica uma
  pré-release "Trilho 1.1.0 (build N)". Para levar para a `master`, abra um PR
  `redesign` → `master`.

## O que conferir no celular
1. **Instalar por cima** da 1.0.1 (`adb install -r` ou o APK da pré-release)
   e confirmar que tarefas, eventos, lembretes, categorias, modelos e PIN
   continuam lá. Se o APK do celular foi assinado com a chave de release (via
   secrets), instale um APK gerado pelo CI com os mesmos secrets.
2. **Cores das categorias**: as 7 do seed devem estar nas cores novas
   (Trabalho azul, Estudo lavanda, Casa verde etc.). Uma cor que você
   escolheu à mão deve continuar igual.
3. **Ícone, ícone temático (Android 13+) e splash** com o "T" que vira ✓
   sobre `#0F1211`. **Ícone da notificação** com o símbolo novo (use "Testar
   lembrete em 1 minuto" em Mais › Notificações).
4. **Temas escuro, claro e automático** (Mais › Preferências): contraste,
   cartões com borda só no claro, barra de navegação.
5. **Hoje**: anel, "próximo às", chip de atrasadas, "Reagendar tudo para
   hoje", concluir pela caixa (risco animado e vibração) e arrastar para
   concluir ou adiar.
6. **Agenda**: Mês (bolinhas, hoje e dia selecionado), Semana e Dia (blocos,
   linha do agora, toque longo para criar), Lista, setas, "Hoje" e o botão de
   tarefas no calendário.
7. **Adição rápida**: digitar "Mercado amanhã 18h @compras !2" e conferir os
   chips; tocar no × de um chip; alternar Tarefa/Evento; "Mais detalhes".
8. **Tarefas**: filtros com contagem, agrupar por prazo, categoria e ordem
   manual (arrastar pela alça).
9. **Estatísticas**: 7, 30, 90 dias e Tudo, gráfico, mapa de calor.
10. **Telas estreitas e fonte grande**: o cabeçalho da Agenda tem 4 botões; em
    celular estreito com fonte grande, o título do mês pode ser cortado com
    reticências.
11. **Datas e horas** nos seletores de data e hora com o tema novo.
