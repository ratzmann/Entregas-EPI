import 'package:entregas_epi/app.dart';
import 'package:entregas_epi/data/database.dart';
import 'package:entregas_epi/data/models.dart';
import 'package:entregas_epi/data/repositorios.dart';
import 'package:entregas_epi/services/app_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  /// O banco faz I/O real; deixa as operações pendentes terminarem e redesenha.
  Future<void> aguardarBanco(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
  }

  /// Abre o app já logado com o usuário de demonstração. [antes] roda no banco
  /// antes da primeira tela.
  Future<Database> abrirLogado(
    WidgetTester tester, {
    Future<void> Function(Database db)? antes,
  }) async {
    SharedPreferences.setMockInitialValues({'usuario_logado_id': 1});
    final (db, sessao) = (await tester.runAsync(() async {
      final db = await AppDatabase.abrir(caminho: inMemoryDatabasePath);
      await antes?.call(db);
      final sessao = Sessao(
        UsuarioRepositorio(db),
        await SharedPreferences.getInstance(),
      );
      await sessao.restaurar();
      return (db, sessao);
    }))!;
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppServices(db: db, sessao: sessao, child: const EntregasEpiApp()),
    );
    await aguardarBanco(tester);
    return db;
  }

  Future<void> inserirEpiVencendoEm(Database db, int dias) async {
    final n = DateTime.now();
    await EpiRepositorio(db).salvar(
      Epi(
        nome: 'Abafador concha',
        ca: '777',
        validadeCa: DateTime(n.year, n.month, n.day).add(Duration(days: dias)),
        estoque: 10,
        periodicidadeDias: 180,
        categoria: CategoriaEpi.auditiva,
      ),
    );
  }

  testWidgets('aba EPIs filtra por categoria e avisa CA a vencer', (
    tester,
  ) async {
    final db = await abrirLogado(
      tester,
      antes: (db) => inserirEpiVencendoEm(db, 10),
    );

    await tester.tap(find.text('EPIs').last);
    await aguardarBanco(tester);
    expect(find.text('CA VENCE EM 10 DIAS'), findsOneWidget);

    final chip = find.widgetWithText(ChoiceChip, 'Mãos e braços');
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await aguardarBanco(tester);
    expect(find.text('Luva nitrílica'), findsOneWidget);
    expect(find.text('Abafador concha'), findsNothing);

    // Editar e salvar um EPI não pode perder o filtro escolhido.
    await tester.tap(find.text('Luva nitrílica'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('SALVAR ALTERAÇÕES'));
    await tester.tap(find.text('SALVAR ALTERAÇÕES'));
    await aguardarBanco(tester);
    await tester.pumpAndSettle();
    expect(find.text('Luva nitrílica'), findsOneWidget);
    expect(find.text('Abafador concha'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'capacete');
    await aguardarBanco(tester);
    expect(find.text('Nenhum EPI nesta categoria'), findsOneWidget);

    await tester.runAsync(db.close);
  });

  testWidgets('painel lista CAs vencidos e a vencer', (tester) async {
    final db = await abrirLogado(
      tester,
      antes: (db) => inserirEpiVencendoEm(db, 10),
    );

    expect(find.text('CAs vencidos ou a vencer'), findsOneWidget);
    final secao = find.text('CAS VENCENDO · PRÓXIMOS 30 DIAS');
    final lista = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(secao, 200, scrollable: lista);
    // O PFF2 dos dados de demonstração tem CA vencido em 01/10/2026.
    await tester.scrollUntilVisible(
      find.text('Abafador concha'),
      200,
      scrollable: lista,
    );
    expect(find.text('Respirador PFF2'), findsOneWidget);
    expect(find.text('CA 777'), findsOneWidget);

    await tester.runAsync(db.close);
  });

  testWidgets('nova entrega agrupa EPIs por categoria', (tester) async {
    final db = await abrirLogado(tester);

    await tester.tap(find.text('NOVA ENTREGA'));
    await aguardarBanco(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('MÃOS E BRAÇOS'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('CABEÇA'), findsOneWidget);
    expect(find.text('CONTRA QUEDAS'), findsNothing);
    // 6 EPIs de demonstração: divisores só entre eles, nenhum após o último.
    final cardEpis = find.ancestor(
      of: find.text('Luva nitrílica'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: cardEpis, matching: find.byType(Divider)),
      findsNWidgets(5),
    );

    await tester.runAsync(db.close);
  });
}
