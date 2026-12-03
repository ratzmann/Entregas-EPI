import 'dart:io';
import 'dart:typed_data';

import 'package:entregas_epi/core/formatos.dart';
import 'package:entregas_epi/core/senha.dart';
import 'package:entregas_epi/data/database.dart';
import 'package:entregas_epi/data/models.dart';
import 'package:entregas_epi/data/repositorios.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  group('Formatos', () {
    test('valida CPF', () {
      expect(Formatos.cpfValido('529.982.247-25'), isTrue);
      expect(Formatos.cpfValido('52998224725'), isTrue);
      expect(Formatos.cpfValido('529.982.247-26'), isFalse);
      expect(Formatos.cpfValido('111.111.111-11'), isFalse);
    });

    test('formata periodicidade', () {
      expect(Formatos.periodicidade(365), '1 ano');
      expect(Formatos.periodicidade(90), '3 meses');
      expect(Formatos.periodicidade(7), '7 dias');
    });

    test('formata prazo do CA', () {
      expect(Formatos.prazoCa(0), 'CA vence hoje');
      expect(Formatos.prazoCa(1), 'CA vence em 1 dia');
      expect(Formatos.prazoCa(12), 'CA vence em 12 dias');
    });
  });

  group('Epi', () {
    DateTime hojeMais(int d) {
      final n = DateTime.now();
      return DateTime(n.year, n.month, n.day).add(Duration(days: d));
    }

    Epi epi(DateTime validade) => Epi(
      nome: 'X',
      ca: '1',
      validadeCa: validade,
      estoque: 1,
      periodicidadeDias: 30,
    );

    test('CA a vencer nos limites de 30 dias', () {
      expect(epi(hojeMais(-1)).caVencido, isTrue);
      expect(epi(hojeMais(-1)).caVencendo, isFalse);
      expect(epi(hojeMais(0)).diasParaVencerCa, 0);
      expect(epi(hojeMais(0)).caVencendo, isTrue);
      expect(epi(hojeMais(30)).caVencendo, isTrue);
      expect(epi(hojeMais(31)).caVencendo, isFalse);
      expect(epi(hojeMais(31)).diasParaVencerCa, 31);
    });

    test('alertasCa lista vencidos primeiro e ignora os distantes', () {
      final r = alertasCa([
        epi(hojeMais(20)),
        epi(hojeMais(90)),
        epi(hojeMais(-5)),
      ]);
      expect(r.map((e) => e.diasParaVencerCa), [-5, 20]);
    });

    test('categoria desconhecida vira outros', () {
      expect(CategoriaEpi.fromNome('xyz'), CategoriaEpi.outros);
      expect(CategoriaEpi.fromNome(null), CategoriaEpi.outros);
      expect(CategoriaEpi.fromNome('maosBracos'), CategoriaEpi.maosBracos);
    });

    test('sugere categoria pelo nome', () {
      final casos = {
        'Luva nitrílica': CategoriaEpi.maosBracos,
        'ÓCULOS de proteção': CategoriaEpi.olhosFace,
        'oculos ampla visao': CategoriaEpi.olhosFace,
        'Capacete classe B': CategoriaEpi.cabeca,
        'Protetor auricular plug': CategoriaEpi.auditiva,
        'Abafador concha': CategoriaEpi.auditiva,
        'Respirador PFF2': CategoriaEpi.respiratoria,
        'Máscara semifacial': CategoriaEpi.respiratoria,
        'Botina com bico': CategoriaEpi.pesPernas,
        'Cinto paraquedista': CategoriaEpi.quedas,
        'Talabarte duplo': CategoriaEpi.quedas,
        'Avental de raspa': CategoriaEpi.troncoCorpo,
        'Creme protetor': CategoriaEpi.outros,
        'Máscara de solda': CategoriaEpi.olhosFace,
        'Capacete com viseira': CategoriaEpi.cabeca,
        'Avental abotoado': CategoriaEpi.troncoCorpo,
        'Botas de PVC': CategoriaEpi.pesPernas,
      };
      casos.forEach((nome, esperado) {
        expect(CategoriaEpi.sugerirPeloNome(nome), esperado, reason: nome);
      });
    });
  });

  test('hash de senha confere só com a senha correta', () {
    final h = Senha.gerarHash('segredo');
    expect(Senha.confere('segredo', h), isTrue);
    expect(Senha.confere('outra', h), isFalse);
    expect(h, isNot(contains('segredo')));
  });

  group('Banco de dados', () {
    late Database db;

    setUp(() async {
      db = await AppDatabase.abrir(caminho: inMemoryDatabasePath);
    });
    tearDown(() => db.close());

    test('autentica o usuário de demonstração', () async {
      final repo = UsuarioRepositorio(db);
      expect(await repo.autenticar('admin@hc.com', 'hc123456'), isNotNull);
      expect(await repo.autenticar('ADMIN@hc.com ', 'hc123456'), isNotNull);
      expect(await repo.autenticar('admin@hc.com', 'errada'), isNull);
    });

    test('não permite e-mail duplicado', () async {
      final repo = UsuarioRepositorio(db);
      expect(
        () => repo.cadastrar('Outro', 'admin@hc.com', '123456'),
        throwsA(isA<RegraNegocioException>()),
      );
    });

    test('registrar entrega baixa o estoque', () async {
      final epis = EpiRepositorio(db);
      final entregas = EntregaRepositorio(db);
      final capacete = (await epis.listar(busca: 'Capacete')).single;

      final id = await entregas.registrar(
        NovaEntrega(
          colaboradorId: 1,
          usuarioId: 1,
          data: DateTime.now(),
          quantidadePorEpi: {capacete.id!: 2},
          foto: Uint8List.fromList([1, 2, 3]),
        ),
      );

      final depois = (await epis.listar(busca: 'Capacete')).single;
      expect(depois.estoque, capacete.estoque - 2);
      final entrega = await entregas.porId(id);
      expect(entrega!.itens.single.quantidade, 2);
      expect(entrega.foto, [1, 2, 3]);
      expect(await entregas.listar(colaboradorId: 1), hasLength(1));
    });

    test('estoque insuficiente não grava nada', () async {
      final epis = EpiRepositorio(db);
      final entregas = EntregaRepositorio(db);
      final luva = (await epis.listar(busca: 'Luva')).single;
      final capacete = (await epis.listar(busca: 'Capacete')).single;

      await expectLater(
        entregas.registrar(
          NovaEntrega(
            colaboradorId: 1,
            usuarioId: 1,
            data: DateTime.now(),
            quantidadePorEpi: {capacete.id!: 1, luva.id!: luva.estoque + 1},
          ),
        ),
        throwsA(isA<RegraNegocioException>()),
      );

      expect(
        (await epis.listar(busca: 'Capacete')).single.estoque,
        capacete.estoque,
      );
      expect(await entregas.listar(), isEmpty);
    });

    test('aponta troca vencida pela periodicidade', () async {
      final epis = EpiRepositorio(db);
      final pff2 = (await epis.listar(busca: 'PFF2'))
          .single; // troca a cada 7 dias
      await EntregaRepositorio(db).registrar(
        NovaEntrega(
          colaboradorId: 2,
          usuarioId: 1,
          data: DateTime.now().subtract(const Duration(days: 10)),
          quantidadePorEpi: {pff2.id!: 1},
        ),
      );

      final trocas = await EntregaRepositorio(db).trocasPrevistas();
      expect(trocas.single.vencida, isTrue);
      expect(trocas.single.colaboradorId, 2);
    });

    test('filtra EPIs por categoria e busca', () async {
      final epis = EpiRepositorio(db);
      final maos = await epis.listar(categoria: CategoriaEpi.maosBracos);
      expect(maos.map((e) => e.nome), ['Luva nitrílica']);
      expect(
        await epis.listar(
          categoria: CategoriaEpi.maosBracos,
          busca: 'capacete',
        ),
        isEmpty,
      );
      expect((await epis.listar()).length, 6);
    });

    test('editar EPI preserva a categoria', () async {
      final epis = EpiRepositorio(db);
      final luva = (await epis.listar(busca: 'Luva')).single;
      await epis.salvar(
        Epi(
          id: luva.id,
          nome: luva.nome,
          ca: luva.ca,
          validadeCa: luva.validadeCa,
          estoque: 99,
          periodicidadeDias: luva.periodicidadeDias,
          categoria: luva.categoria,
        ),
      );
      final salvo = (await epis.listar(busca: 'Luva')).single;
      expect(salvo.categoria, CategoriaEpi.maosBracos);
      expect(salvo.estoque, 99);
    });
  });

  test('migração 2→3 mantém EPIs e sugere categoria', () async {
    final dir = await Directory.systemTemp.createTemp('epi_mig');
    final caminho = p.join(dir.path, 'v2.db');
    final v2 = await databaseFactory.openDatabase(
      caminho,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (d, _) async {
          await d.execute(
            'CREATE TABLE epis (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'nome TEXT NOT NULL, ca TEXT NOT NULL, validade_ca TEXT NOT NULL, '
            'estoque INTEGER NOT NULL, periodicidade_dias INTEGER NOT NULL)',
          );
          for (final nome in ['Luva de raspa', 'Creme protetor']) {
            await d.insert('epis', {
              'nome': nome,
              'ca': '1',
              'validade_ca': '2030-01-01',
              'estoque': 3,
              'periodicidade_dias': 30,
            });
          }
        },
      ),
    );
    await v2.close();

    final db = await AppDatabase.abrir(caminho: caminho);
    final lista = await EpiRepositorio(db).listar();
    expect(
      {for (final e in lista) e.nome: e.categoria},
      {
        'Creme protetor': CategoriaEpi.outros,
        'Luva de raspa': CategoriaEpi.maosBracos,
      },
    );
    await db.close();
    await dir.delete(recursive: true);
  });
}
