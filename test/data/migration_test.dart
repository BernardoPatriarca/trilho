// Migration v1 → v2 (redesign "sinal verde"): só as cores antigas do seed
// mudam; tarefas, eventos e categorias continuam lá.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:trilho/core/db/database.dart';
import 'package:trilho/core/db/schema.dart';

void main() {
  sqfliteFfiInit();
  final factory = databaseFactoryFfiNoIsolate;
  late Directory dir;
  late String path;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('trilho_migration');
    path = p.join(dir.path, 'trilho.db');
  });
  tearDown(() => dir.delete(recursive: true));

  test('banco v1 vira v2 trocando só as cores antigas do seed', () async {
    // Monta um banco como o da versão 1.0.1 (schema 1 + seed com cores antigas).
    final v1 = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          for (final sql in migrations[1]!) {
            await db.execute(sql);
          }
          const old = [
            ('Trabalho', '#5B8DEF', 'work'),
            ('Estudo', '#A97CF8', 'school'),
            ('Casa', '#E0A43A', 'home'),
            ('Pessoal', '#3FB8A9', 'person'),
            ('Saúde', '#F0637A', 'favorite'),
            ('Finanças', '#4CB86A', 'payments'),
            ('Compras', '#F08A3C', 'shopping_cart'),
          ];
          for (final (i, (n, c, ic)) in old.indexed) {
            await db.insert('categoria', {'nome': n, 'cor': c, 'icone': ic, 'ordem': i, 'ativo': 1});
          }
        },
        singleInstance: false,
      ),
    );
    // Cor escolhida à mão e categoria renomeada com cor antiga.
    final custom = await v1.insert('categoria', {'nome': 'Carro', 'cor': '#D96BC9', 'icone': 'directions_car'});
    await v1.update('categoria', {'nome': 'Emprego'}, where: 'nome = ?', whereArgs: ['Trabalho']);
    final cat = (await v1.query('categoria', where: 'nome = ?', whereArgs: ['Emprego'])).single['id'];
    const ts = '2026-11-17T10:00:00';
    await v1.insert('tarefa', {'titulo': 'Relatório', 'categoria_id': cat, 'criada_em': ts, 'atualizada_em': ts});
    await v1.insert('evento', {
      'titulo': 'Dentista',
      'inicio': ts,
      'fim': '2026-11-17T11:00:00',
      'categoria_id': custom,
      'criado_em': ts,
      'atualizado_em': ts,
    });
    await v1.close();

    final v2 = await openWithFactory(factory, path);
    expect(await v2.getVersion(), 2);
    final colors = {for (final r in await v2.query('categoria')) r['nome'] as String: r['cor'] as String};
    expect(colors, {
      'Emprego': '#8DB4F0',
      'Estudo': '#B7A3EE',
      'Casa': '#7FD89B',
      'Pessoal': '#6FCBD1',
      'Saúde': '#E79AC0',
      'Finanças': '#C9D36A',
      'Compras': '#F2B65A',
      'Carro': '#D96BC9',
    });
    final task = (await v2.query('tarefa')).single;
    expect(task['titulo'], 'Relatório');
    expect(task['categoria_id'], cat);
    final event = (await v2.query('evento')).single;
    expect(event['titulo'], 'Dentista');
    expect(event['categoria_id'], custom);
    await v2.close();
  });

  test('banco novo já nasce com as cores novas', () async {
    final db = await openWithFactory(factory, path);
    final colors = (await db.query('categoria', orderBy: 'ordem')).map((r) => r['cor']).toList();
    expect(colors, seedCategories.map((c) => c.$2).toList());
    expect(colors.where(seedColorsV2.containsKey), isEmpty);
    await db.close();
  });
}
