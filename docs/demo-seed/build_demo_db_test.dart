// Gera um banco demo (dados fictícios) para as capturas do README.
// Não roda no CI: só com
//   flutter test docs/demo-seed/build_demo_db_test.dart --dart-define=DEMO_DB=build/demo/trilho.db
// As datas são relativas ao dia em que o script roda.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:trilho/core/db/database.dart';
import 'package:trilho/domain/models.dart';
import 'package:trilho/features/events/event_repository.dart';
import 'package:trilho/features/settings/config_repository.dart';
import 'package:trilho/features/tasks/task_repository.dart';

const _out = String.fromEnvironment('DEMO_DB');
const _theme = String.fromEnvironment('TEMA', defaultValue: 'escuro');

// Categorias do seed: 1 Trabalho, 2 Estudo, 3 Casa, 4 Pessoal, 5 Saúde, 6 Finanças, 7 Compras.
void main() {
  test('banco demo', () async {
    if (_out.isEmpty) return;
    final file = File(_out);
    if (file.existsSync()) file.deleteSync();
    file.parent.createSync(recursive: true);
    sqfliteFfiInit();
    final db = await openWithFactory(databaseFactoryFfi, file.absolute.path);

    // Fixed at 10:30 of the current day, the same time capture.sh sets on the emulator.
    final clock = DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);
    final now = today.add(const Duration(hours: 10, minutes: 30));
    DateTime day(int offset) => today.add(Duration(days: offset));
    DateTime at(int offset, int h, [int m = 0]) => DateTime(today.year, today.month, today.day + offset, h, m);

    Task t(
      String title, {
      int? due,
      int? min,
      int p = 4,
      int? cat,
      bool done = false,
      DateTime? doneAt,
      bool pin = false,
      int? est,
      String? desc,
    }) => Task(
      title: title,
      description: desc,
      dueDate: due == null ? null : day(due),
      dueMinutes: min,
      priority: p,
      categoryId: cat,
      status: done ? TaskStatus.concluida : TaskStatus.pendente,
      completedAt: done ? (doneAt ?? now) : null,
      pinnedToday: pin,
      estimateMin: est,
      createdAt: done
          ? (doneAt ?? now).subtract(Duration(hours: 6 + title.length % 40))
          : now.subtract(const Duration(days: 5)),
      updatedAt: now,
    );

    final tasks = TaskRepository(db);
    Future<void> task(
      Task task, {
      List<ChecklistItem> list = const [],
      List<String> tags = const [],
      RecurrenceRule? rule,
    }) => tasks.save(
      TaskDraft(task: task, checklist: list, tagNames: tags, rule: rule),
      now: task.createdAt,
    );

    // Hoje
    await task(t('Revisar a proposta do cliente Atlas', due: 0, min: 11 * 60, p: 1, cat: 1, est: 45), tags: ['atlas']);
    await task(t('Enviar o orçamento da reforma', due: 0, min: 16 * 60, p: 2, cat: 3));
    await task(
      t('Ir ao mercado', due: 0, p: 3, cat: 7),
      list: const [
        ChecklistItem(text: 'arroz', quantity: '5 kg', checked: true),
        ChecklistItem(text: 'feijão', quantity: '1 kg', checked: true),
        ChecklistItem(text: 'tomate', quantity: '1 kg'),
        ChecklistItem(text: 'café'),
        ChecklistItem(text: 'leite', quantity: '6 un'),
        ChecklistItem(text: 'pão de forma'),
      ],
      tags: ['casa'],
      rule: RecurrenceRule(freq: Freq.semanal, weekdays: [today.weekday]),
    );
    await task(t('Pagar a conta de luz', due: 0, p: 2, cat: 6));
    await task(t('Ler o capítulo 4 de Estruturas de Dados', due: 0, p: 3, cat: 2, est: 60));
    await task(t('Separar roupas para doação', p: 4, cat: 3, pin: true));
    // Atrasadas
    await task(t('Trocar o filtro da geladeira', due: -2, p: 3, cat: 3));
    await task(t('Responder o e-mail da coordenação', due: -1, p: 2, cat: 2));
    // Próximos dias
    await task(t('Preparar slides da retrospectiva', due: 1, min: 10 * 60, p: 2, cat: 1, est: 90));
    await task(t('Marcar consulta no oftalmologista', due: 1, p: 3, cat: 5));
    await task(t('Renovar o seguro do carro', due: 3, p: 1, cat: 6));
    await task(t('Comprar presente de aniversário da Júlia', due: 2, p: 2, cat: 4));
    await task(t('Atualizar o currículo', due: 4, p: 3, cat: 4));
    await task(t('Lista de exercícios de Cálculo II', due: 5, min: 23 * 60 + 59, p: 1, cat: 2));
    await task(t('Revisar contrato de aluguel', due: 6, p: 3, cat: 6));
    await task(t('Code review do módulo de pagamentos', due: 2, p: 2, cat: 1));
    await task(t('Levar o notebook para manutenção', due: 7, p: 4, cat: 4));
    await task(t('Fazer exames de rotina', due: 9, p: 3, cat: 5));
    // Sem prazo
    await task(t('Organizar fotos de viagem', p: 4, cat: 4));
    await task(t('Pesquisar cursos de fotografia', p: 4, cat: 2));
    await task(t('Consertar a torneira do banheiro', p: 3, cat: 3));
    await task(t('Planejar viagem de férias', p: 4, cat: 4, desc: 'Comparar passagens para julho.'));

    // Concluídas: hoje e as últimas semanas (para as estatísticas).
    await task(t('Ligar para o banco', due: 0, cat: 6, done: true, doneAt: at(0, 8, 40)));
    await task(t('Alongamento da manhã', due: 0, cat: 5, done: true, doneAt: at(0, 7, 15)));
    const done = [
      'Lavar a louça',
      'Enviar relatório semanal',
      'Estudar para a prova',
      'Regar as plantas',
      'Pagar o condomínio',
      'Reunião de planejamento',
      'Corrida no parque',
      'Arrumar o escritório',
      'Revisar anotações da aula',
      'Comprar ração do gato',
      'Atualizar planilha de gastos',
      'Ler artigo sobre SQL',
    ];
    var n = 0;
    for (var d = 1; d <= 34; d++) {
      final count = [3, 1, 4, 2, 0, 5, 2, 3, 1, 2][d % 10];
      for (var k = 0; k < count; k++) {
        final title = done[n % done.length];
        await task(t(title, due: -d, cat: 1 + n % 7, done: true, doneAt: at(-d, 8 + (n * 3) % 12, 10)));
        n++;
      }
    }

    // Eventos
    final events = EventRepository(db);
    Future<void> ev(
      String title,
      DateTime s,
      DateTime e, {
      int? cat,
      RecurrenceRule? rule,
      String? loc,
      bool allDay = false,
    }) => events.save(
      EventDraft(
        event: Event(
          title: title,
          start: s,
          end: e,
          categoryId: cat,
          location: loc,
          allDay: allDay,
          createdAt: now,
          updatedAt: now,
        ),
        rule: rule,
      ),
      now: now,
    );
    final weekStart = today.subtract(Duration(days: today.weekday - 1 + 21));
    DateTime ws(int addDays, int h, [int m = 0]) =>
        DateTime(weekStart.year, weekStart.month, weekStart.day + addDays, h, m);
    await ev(
      'Daily do time',
      ws(0, 9),
      ws(0, 9, 15),
      cat: 1,
      rule: const RecurrenceRule(freq: Freq.semanal, weekdays: [1, 2, 3, 4, 5]),
      loc: 'Meet',
    );
    await ev(
      'Academia',
      ws(0, 7),
      ws(0, 8),
      cat: 5,
      rule: const RecurrenceRule(freq: Freq.semanal, weekdays: [1, 3, 5]),
    );
    await ev(
      'Aula de inglês',
      ws(1, 19),
      ws(1, 20, 30),
      cat: 2,
      rule: const RecurrenceRule(freq: Freq.semanal, weekdays: [2, 4]),
      loc: 'Escola Central',
    );
    await ev('Almoço com a Marina', at(0, 12, 30), at(0, 13, 30), cat: 4, loc: 'Restaurante Jardim');
    await ev('Reunião com o cliente Atlas', at(0, 15), at(0, 16), cat: 1, loc: 'Sala 2');
    await ev('Dentista', at(1, 14, 30), at(1, 15, 30), cat: 5, loc: 'Clínica Sorriso');
    await ev('Aniversário da Júlia', day(3), day(3), cat: 4, allDay: true);
    await ev('Churrasco em família', at(2, 12), at(2, 16), cat: 4, loc: 'Casa da vó');
    await ev('Entrega do trabalho final', at(5, 18), at(5, 19), cat: 2);
    await ev('Revisão do carro', at(4, 8), at(4, 10), cat: 6, loc: 'Oficina do Paulo');
    await ev('Cinema', at(-2, 20), at(-2, 22, 30), cat: 4);
    await ev('Retrospectiva da sprint', at(-4, 16), at(-4, 17), cat: 1);
    await ev('Consulta nutricionista', at(-8, 10), at(-8, 11), cat: 5);
    await ev('Show no parque', at(9, 19), at(9, 23), cat: 4);
    await ev('Viagem para a praia', day(12), day(14), cat: 4, allDay: true);

    final config = ConfigRepository(db);
    await config.set(ConfigRepository.onboarded, '1');
    await config.set(ConfigRepository.theme, _theme);
    await db.close();
  });
}
