# Como passar para o Claude Code

Abra o Claude Code na pasta do Trilho e cole **uma** das mensagens.

## Uma etapa por vez (recomendado)

```
Leia design/prompt-claude-code.md e siga exatamente o que está lá. Comece pela Etapa 0: execute, me mande o relatório e pare.
```

Depois, a cada etapa: `Pode seguir para a Etapa N.`

## Tudo de uma vez (enquanto estou fora)

```
Leia design/prompt-claude-code.md. Vou estar ausente: faça a Etapa 0 e depois as Etapas 1 a 8 em sequência, sem me fazer perguntas, numa branch nova chamada redesign criada a partir da master. Ignore as instruções de "pare e espere" do arquivo. Em cada etapa, rode flutter analyze e flutter test e faça um commit. Pare só se não conseguir corrigir um erro depois de 3 tentativas ou se precisar mexer em banco ou regra de negócio além da migration de cores da Etapa 2. No fim, faça push da branch redesign e escreva design/RELATORIO-REDESIGN.md com o que foi feito, o que ficou pendente e o que eu devo conferir no celular.
```

Antes de sair: Claude Code em modo de aprovação automática e notebook na tomada, sem suspender.
