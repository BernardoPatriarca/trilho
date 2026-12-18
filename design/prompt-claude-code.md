Quero refazer a identidade visual e o visual das telas do Trilho, **sem mudar nenhuma funcionalidade**. É o app que eu uso todo dia: tarefas, eventos, recorrências, lembretes, adição rápida com linguagem natural, agenda, estatísticas, busca, categorias, modelos, backup e PIN têm que continuar exatamente iguais. Trabalhe na branch `master` (a Etapa 0 deixa ela pronta).

Leia antes o `README.md` e o `LEIAME-RELEASE.md` do projeto. Todo o design está em `design/`: leia `design/README.md` e abra `design/mockups/marca.html` e `design/mockups/telas.html` (capturas em `design/mockups/screenshots/`). O resultado tem que ficar igual aos mockups: identidade **sinal verde**, temas escuro e claro, cores chapadas, muito respiro, títulos em caixa normal, sem lavanda, sem neon, sem degradê.

## Como trabalhar

- **Uma etapa por vez.** Antes de editar, me mostre um plano curto (arquivos e riscos). Depois siga sem esperar, a menos que algo contradiga este pedido: aí pare e pergunte.
- Não adiante etapas. Não mude regras de domínio, parser da adição rápida, repositórios, providers, notificações, rotas nem textos de regra (só caixa alta → caixa normal e o que estiver escrito aqui). A única mudança de banco permitida é a migration de cores da Etapa 2.
- Nenhum pacote novo.
- Ao fim de cada etapa:
  1. `flutter analyze` sem erros nem avisos e `flutter test` passando (inclusive os testes de tela estreita, se existirem).
  2. Rode no emulador ou no celular (`flutter run`) e compare as telas da etapa com os mockups, **nos dois temas**. Se não conseguir rodar, diga no relatório.
  3. Commit em português, descritivo.
  4. Relatório: o que foi feito, arquivos alterados, resultado do analyze/test, o que eu devo conferir no celular.
  5. **Pare** e espere eu mandar a próxima.

---

## Etapa 0 — Organizar o repositório

No GitHub já existe a branch `master`, igual à `ccr-00358467-63tpae` (commit `42227b8`, versão 1.0.1, a que está no celular). A pasta `design/` está aqui na pasta do projeto, ainda sem commit.

1. `git fetch origin` e `git checkout -B master origin/master` (a pasta `design/` não é versionada ainda, então não há conflito). Confirme com `git log -1` que está em `42227b8`.
2. Faça commit da pasta `design/` na `master` (`docs: pacote de design do redesign "sinal verde"`) e `git push -u origin master`.
3. Torne a `master` a branch padrão: `gh repo edit BernardoPatriarca/trilho --default-branch master`. Se o `gh` não estiver instalado ou autenticado, não tente outro caminho: diga no relatório que eu preciso trocar em Settings › General › Default branch.
4. Só depois que a `master` for a padrão: apague a branch antiga no GitHub (`git push origin --delete ccr-00358467-63tpae`) e localmente (`git branch -D ccr-00358467-63tpae`). As tags `v1.0.0-build.6` e `v1.0.1-build.7` ficam.
5. Esta etapa não roda `flutter analyze`/`test` (não muda código). Relatório curto e pare.

## Etapa 1 — Marca, ícone, splash e fontes

1. **Branding**: substitua o conteúdo de `assets/branding/` pelos arquivos de `design/app-icon/` (mesmos nomes).
2. **Ícone e splash**: no `pubspec.yaml`, troque `#12161C` por `#0F1211` em `flutter_launcher_icons` e em `flutter_native_splash` (todas as cores, inclusive `android_12`). Regere com `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create` e confira `android/app/src/main/res/`.
3. **Fontes**: copie `design/fonts/*.ttf` e as licenças para `assets/fonts/`. No `pubspec.yaml`, troque as famílias `Oswald` e `Rubik` por `SpaceGrotesk` (500, 600, 700) e `InstrumentSans` (400, 500, 600, 700). Apague os arquivos da Oswald e da Rubik.
4. Procure outros usos do ícone antigo (trilho em perspectiva) — tela de PIN/onboarding, “Sobre”, `README.md` — e troque pelo `design/logo/` adequado (SVG via o que o projeto já usa; se não houver suporte a SVG, use PNG gerado a partir dele, sem pacote novo).

## Etapa 2 — Tema e cores de categoria

1. Em `lib/app/theme.dart`, substitua os valores de `TrilhoColors` (escuro e claro) e as constantes de fonte pelo conteúdo de `design/tokens/trilho_colors.dart`. Mantenha os campos atuais (`background`, `surface`, `surfaceHigh`, `border`, `text`, `textSecondary`, `accent`, `onAccent`, `error`, `warning`, `success`) e acrescente `surfaceHighest`, `borderStrong`, `textFaint`, `accentStrong`, `accentSoft`, `warningSoft`, `errorSoft`, `info`, `infoSoft` (incluindo `copyWith`/`lerp`). `success` = `accent`. Ajuste o import do arquivo de tokens ao projeto (use `package:flutter/material.dart`).
2. **Prioridade**: cores de prioridade 1/2/3/sem vêm de `prioridadeEscuro`/`prioridadeClaro` (coral, âmbar, azul, neutro). Ache onde a prioridade é pintada hoje (`lib/domain/priority.dart`, `task_tile`) e troque só a cor.
3. Reescreva o `ColorScheme` e o tema:
   - `primary` = `accent`, `onPrimary` = `onAccent`, `primaryContainer`/`secondaryContainer` = `accentSoft`, `onPrimaryContainer` = `accentStrong` (escuro) / `accent` (claro); `error` = `error`; superfícies conforme a classe nova.
   - Títulos (`display*`, `headline*`, `titleLarge`) em `SpaceGrotesk` 600, sem `letterSpacing` positivo; o resto em `InstrumentSans`. `numberStyle` passa a usar `SpaceGrotesk` com números tabulares (mesma assinatura).
   - **AppBar**: título 30/600 à esquerda, fundo `background`, sem tint; subtítulo pequeno em cima quando houver (data, ano).
   - **Card**: `surface`, raio 20, **sem borda** no escuro; no claro, `surface` branco com borda 1 px `border`.
   - **NavigationBar**: fundo `surface`, borda superior 1 px `border`, indicador `accentSoft`, ícone selecionado `accent`, rótulo selecionado `text`, demais `textFaint`, altura 68.
   - **FAB**: `accent`/`onAccent`, raio 18, sem sombra forte.
   - **FilledButton**: `accent`/`onAccent`, altura 52, raio 16. **Outlined**: borda `borderStrong`, texto `text`. **Text**: `accent`.
   - **Chip/FilterChip/ChoiceChip**: raio 10, fundo `surfaceHigh`, selecionado `accentSoft` com texto `accent`, sem borda.
   - **SegmentedButton**: trilho `surface`, selecionado `surfaceHighest`, texto selecionado `text`.
   - **Input**: preenchido `surfaceHigh`, raio 14, sem borda até o foco (1,5 px `accent`).
   - **BottomSheet** (raio 24 no topo, `surface`), **Dialog**, **SnackBar**, **Switch**, **Checkbox**, **DatePicker/TimePicker**, **ProgressIndicator** coerentes com isso.
4. **Cores de categoria**: troque `categoryPalette` (`lib/core/utils/icons.dart`) pelas 10 cores `categorias` dos tokens e as cores de `seedCategories` (`lib/core/db/schema.dart`) por: Trabalho `#8DB4F0`, Estudo `#B7A3EE`, Casa `#7FD89B`, Pessoal `#6FCBD1`, Saúde `#E79AC0`, Finanças `#C9D36A`, Compras `#F2B65A`. Crie **uma migration nova** (suba `schemaVersion` de 1 para 2, sem editar a migration publicada) que só faz `UPDATE categoria SET cor = <nova> WHERE cor = <antiga>` para essas 7 cores antigas do seed (`#5B8DEF`→`#8DB4F0`, `#A97CF8`→`#B7A3EE`, `#E0A43A`→`#7FD89B`, `#3FB8A9`→`#6FCBD1`, `#F0637A`→`#E79AC0`, `#4CB86A`→`#C9D36A`, `#F08A3C`→`#F2B65A`, as mesmas trocas do seed). Observação: a troca por cor (e não por nome) é proposital, para não mexer em cor escolhida à mão. Cores fora dessa lista ficam como estão. Teste a migration (banco v1 → v2 mantém tarefas, eventos e categorias). O check da cor selecionada no seletor deixa de usar `0xFF12161C` fixo.
5. Títulos em CAIXA ALTA (`'HOJE'`, `'AGENDA'`, `'ESTATÍSTICAS'`, `'ADIÇÃO RÁPIDA'`, e o que houver em `tasks_page`, `categories_page`, `common.dart`, `.toUpperCase()`) viram caixa normal. Rótulos de seção pequenos dentro de listas (“ATRASADAS”, “HOJE”, “PRÓXIMOS DIAS”) podem ficar em caixa alta, 11,5/600, espaçados, em `textSecondary` — é o único lugar.

## Etapa 3 — Componentes compartilhados e navegação

Em `lib/core/widgets/common.dart`, `task_tile` e onde mais estiverem:
- **Cabeçalho de tela**: subtítulo opcional em cima (13, `textSecondary`) + título 30/600; ações em botões quadrados de 40 px, raio 12, fundo `surfaceHigh`.
- **TaskTile**: checkbox redondo-quadrado de 22 px, raio 7, borda 2 px na cor da prioridade (sem prioridade = `borderStrong`); marcado = fundo `accent` com ✓ `onAccent`, título riscado em `textFaint`. Linha de meta em 12,5: horário, “Ontem” em `error` quando atrasada, tag da categoria (bolinha + nome, fundo `surfaceHigh`, raio 7), progresso do checklist “2/6”, ícone de recorrência. Divisor 1 px `border` entre itens.
- **Evento em lista**: horário início/fim em `SpaceGrotesk` (fim menor, `textFaint`), barra vertical 3 px na cor da categoria, título e linha de apoio.
- **Anel de progresso** do dia: 64 px, trilho `surfaceHighest`, arco `accent`, porcentagem no centro.
- **Chips de estado** (atrasada, contagem): fundo `errorSoft`/`warningSoft`/`accentSoft` com texto na cor forte.
- **Estado vazio**: ícone outlined fino em `textFaint`, uma frase, sem ilustração colorida.
- **Shell**: mesma `NavigationBar` e FAB com o tema novo; destinos e ícones iguais (pode trocar para variantes outlined/filled coerentes).

## Etapa 4 — Hoje

Igual à primeira tela de `telas.html` (e à sétima, no claro): subtítulo com a data por extenso, título “Hoje”, busca à direita. Card de progresso (anel + “3 de 5 tarefas feitas” + “2 compromissos · próximo às 14:00” — use só os dados que a tela já calcula; se algum não existir, mostre o que já existe). Card “Agenda” com os eventos do dia e “Ver dia” em `accent`. Card “Tarefas” com chip “1 atrasada” e as tarefas no novo `TaskTile`. Seções e textos de estado iguais aos atuais.

## Etapa 5 — Agenda

Segunda e terceira telas (e a oitava, no claro):
- Cabeçalho: ano como subtítulo, mês como título, setas em botões quadrados; botão “Hoje” onde já existe.
- Visões em `SegmentedButton` (Mês · Semana · Dia · Lista), com os mesmos comportamentos.
- **Mês**: grade com iniciais dos dias em `textFaint`, dias de outros meses em `textFaint`, **hoje** em círculo `accent` com número `onAccent`, dia selecionado com fundo `surfaceHigh`; até 3 bolinhas de 4 px por dia nas cores das categorias. Abaixo, card do dia selecionado com contagem e itens.
- **Dia/Semana**: linhas de hora 1 px `border` com rótulo em `textFaint`; blocos de evento com fundo da cor da categoria a ~16% sobre `surface`, borda esquerda 3 px na cor cheia, título 12,5/600 e horário; **linha do agora** 2 px `error` com bolinha. Eventos de dia inteiro num card acima.
- **Lista**: mesmos itens de evento/tarefa, agrupados por dia com rótulo de seção.

## Etapa 6 — Tarefas, detalhe e adição rápida

- **Tarefas** (quarta tela): filtros como chips (“Abertas · 14”, …) com os mesmos filtros de hoje; grupos com rótulo de seção e cards com `TaskTile`.
- **Detalhe/formulário de tarefa e evento, checklist, lista do mercado**: campos preenchidos, seções em cards, checklist com o mesmo checkbox, botões no padrão novo.
- **Adição rápida** (quinta tela): sheet com título “Adição rápida”, campo com borda 1,5 px `accent`; os trechos reconhecidos pelo parser (data/hora, `#categoria`, `!prioridade`, `@lista`) **destacados em `accent`** no próprio texto, se o parser já devolver as posições; senão, só mostre os chips de resultado abaixo (sem mexer no parser). Chips de resultado: data/hora (`accentSoft`), categoria (bolinha + nome), prioridade (cor da prioridade, fundo suave). Tarefa/Evento em `SegmentedButton`; “Mais detalhes” (outlined) e “Adicionar” (cheio) lado a lado.

## Etapa 7 — Estatísticas e o resto

- **Estatísticas** (sexta tela): períodos em `SegmentedButton`; card principal com o número grande (`SpaceGrotesk` 44/600, unidade menor), variação com ▲/▼ e texto; gráfico de barras arredondadas (anteriores em `accent` a ~28% sobre `surfaceHigh`, atual em `accent`); “No prazo”, “Sequência”, “Atrasadas agora”, “Adiamentos”, “Tempo médio…” em tiles 2 colunas; mapa de calor com quadradinhos raio 4 em 4 tons de `accent`. Mesmos dados e cálculos.
- **Busca, Mais, Categorias, Modelos, Notificações, Configurações, Backup, PIN/bloqueio e onboarding**: aplique os mesmos componentes, sem mudar fluxos. Tela de PIN com o símbolo novo.

## Etapa 8 — Fechamento

- Remova qualquer cor fixa que tenha sobrado fora de `TrilhoColors`/tokens (liste no relatório se alguma ficar e por quê).
- Atualize o `README.md` (descrição visual, fontes, comandos de ícone/splash) e o `LEIAME-RELEASE.md` se citar cores ou ícone.
- Suba a versão no `pubspec.yaml` de `1.0.1+2` para `1.1.0+3`, para instalar por cima **sem perder dados** (mesmo pacote e mesma assinatura).
- Confirme que o workflow `apk.yml` continua gerando o APK assinado.

## Regras finais

- Funcionalidade e dados intactos. Se uma mudança visual exigir mexer em lógica, pare e pergunte.
- Os dois temas (escuro e claro) e o modo automático têm que ficar bons; contraste legível; nada depende só de cor.
- No fim de cada etapa, pare e espere eu mandar a próxima.
