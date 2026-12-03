# Alertas de CA a vencer e categorias de EPI — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Avisar no app sobre CAs vencidos ou a vencer em até 30 dias e categorizar/filtrar EPIs pelos grupos da NR-6.

**Architecture:** `CategoriaEpi` é um enum Dart gravado como `TEXT` (nome do enum) numa coluna nova de `epis` (banco v3). O alerta de CA é calculado no modelo `Epi` a partir da lista que as telas já carregam. O filtro por categoria entra no `WHERE` de `EpiRepositorio.listar`.

**Tech Stack:** Flutter/Dart, sqflite (testes com `sqflite_common_ffi`), `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-02-alertas-ca-categorias-epi-design.md`

## Global Constraints

- Janela do alerta de CA: **30 dias** (inclusive). Trocas previstas continuam com 15 dias — não mexer em `trocasPrevistas`.
- Sem notificações do sistema, sem pacotes novos.
- Categorias fixas, nesta ordem e com estes rótulos: `cabeca` "Cabeça", `olhosFace` "Olhos e face", `auditiva` "Auditiva", `respiratoria` "Respiratória", `maosBracos` "Mãos e braços", `pesPernas` "Pés e pernas", `troncoCorpo` "Tronco e corpo", `quedas` "Contra quedas", `outros` "Outros".
- Banco: versão **3**; coluna `categoria TEXT NOT NULL DEFAULT 'outros'`.
- Textos de UI em pt-BR, com acentos. Imports de UI seguem o projeto (`package:material_ui/material_ui.dart`).
- Trabalhar no branch `feature/alertas-ca-categorias` (não commitar direto na `main`).

## Review Focus

1. **Contagem de dias com horário de verão / fuso:** `diasParaVencerCa` deve contar dias de calendário; calcular com `DateTime.utc(y, m, d)` dos dois lados, não com `difference` entre datas locais. (Teste no Task 1.)
2. **Valor desconhecido no banco** (ex.: `categoria` = `'xyz'` ou `NULL` vindo de edição manual): `CategoriaEpi.fromNome` cai em `outros` em vez de lançar. (Teste no Task 1.)
3. **Palavra-chave com acento/maiúscula** ("ÓCULOS", "Máscara PFF2"): `sugerirPeloNome` compara sem diferenciar maiúsculas e aceita com e sem acento. (Teste no Task 1.)
4. **Filtro + busca juntos** sem resultado: a lista mostra estado vazio "Nenhum EPI nesta categoria", não a mensagem genérica. (Task 3, verificação manual.)
5. **Salvar EPI existente** não perde a categoria (o `toMap` inclui `categoria` e o form inicia com a do EPI). (Teste no Task 2.)

---

### Task 1: Modelo — `CategoriaEpi` e alerta de CA

**Files:**
- Modify: `lib/data/models.dart` (classe `Epi`, linhas ~80-120)
- Create: `lib/widgets/categoria_icone.dart`
- Test: `test/app_test.dart` (novo `group('Epi')`)

**Interfaces:**
- Produces:
  - `enum CategoriaEpi { cabeca, olhosFace, auditiva, respiratoria, maosBracos, pesPernas, troncoCorpo, quedas, outros }` com `final String rotulo`.
  - `static CategoriaEpi CategoriaEpi.fromNome(String? nome)` — `outros` se nulo/desconhecido.
  - `static CategoriaEpi CategoriaEpi.sugerirPeloNome(String nomeEpi)`.
  - `Epi.categoria` (`CategoriaEpi`, parâmetro nomeado opcional, padrão `CategoriaEpi.outros`); `fromMap` lê `m['categoria']` via `fromNome`; `toMap` grava `'categoria': categoria.name`.
  - `int get Epi.diasParaVencerCa` (negativo se vencido), `bool get Epi.caVencendo`.
  - `List<Epi> alertasCa(List<Epi> epis)` (função top-level em `models.dart`): vencidos + vencendo, ordenados por `validadeCa` crescente.
  - Em `categoria_icone.dart`: `extension CategoriaEpiIcone on CategoriaEpi { IconData get icone; }` (modelo fica sem import de UI).

- [ ] **Step 1: Escrever os testes**

```dart
group('Epi', () {
  DateTime hojeMais(int d) {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).add(Duration(days: d));
  }
  Epi epi(DateTime validade) => Epi(nome: 'X', ca: '1', validadeCa: validade, estoque: 1, periodicidadeDias: 30);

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
    final r = alertasCa([epi(hojeMais(20)), epi(hojeMais(90)), epi(hojeMais(-5))]);
    expect(r.map((e) => e.diasParaVencerCa), [-5, 20]);
  });

  test('categoria desconhecida vira outros', () {
    expect(CategoriaEpi.fromNome('xyz'), CategoriaEpi.outros);
    expect(CategoriaEpi.fromNome(null), CategoriaEpi.outros);
    expect(CategoriaEpi.fromNome('maosBracos'), CategoriaEpi.maosBracos);
  });

  test('sugere categoria pelo nome', () {
    expect(CategoriaEpi.sugerirPeloNome('Luva nitrílica'), CategoriaEpi.maosBracos);
    expect(CategoriaEpi.sugerirPeloNome('ÓCULOS de proteção'), CategoriaEpi.olhosFace);
    expect(CategoriaEpi.sugerirPeloNome('oculos ampla visao'), CategoriaEpi.olhosFace);
    expect(CategoriaEpi.sugerirPeloNome('Capacete classe B'), CategoriaEpi.cabeca);
    expect(CategoriaEpi.sugerirPeloNome('Protetor auricular plug'), CategoriaEpi.auditiva);
    expect(CategoriaEpi.sugerirPeloNome('Abafador concha'), CategoriaEpi.auditiva);
    expect(CategoriaEpi.sugerirPeloNome('Respirador PFF2'), CategoriaEpi.respiratoria);
    expect(CategoriaEpi.sugerirPeloNome('Máscara semifacial'), CategoriaEpi.respiratoria);
    expect(CategoriaEpi.sugerirPeloNome('Botina com bico'), CategoriaEpi.pesPernas);
    expect(CategoriaEpi.sugerirPeloNome('Cinto paraquedista'), CategoriaEpi.quedas);
    expect(CategoriaEpi.sugerirPeloNome('Talabarte duplo'), CategoriaEpi.quedas);
    expect(CategoriaEpi.sugerirPeloNome('Avental de raspa'), CategoriaEpi.troncoCorpo);
    expect(CategoriaEpi.sugerirPeloNome('Creme protetor'), CategoriaEpi.outros);
  });
});
```

(Import `package:entregas_epi/data/models.dart` no topo do arquivo.)

- [ ] **Step 2: Rodar e ver falhar**

Run: `flutter test test/app_test.dart --plain-name Epi`
Expected: FAIL (erros de compilação: `CategoriaEpi`, `caVencendo`, `alertasCa` não definidos).

- [ ] **Step 3: Implementar em `lib/data/models.dart` e `lib/widgets/categoria_icone.dart`**

- `diasParaVencerCa`: `DateTime.utc(v.year, v.month, v.day).difference(DateTime.utc(h.year, h.month, h.day)).inDays`, com `h = DateTime.now()`.
- `caVencendo`: `!caVencido && diasParaVencerCa <= 30`.
- `sugerirPeloNome`: minúsculas + remoção de acentos (mapa simples á/à/â/ã→a, é/ê→e, í→i, ó/ô/õ→o, ú→u, ç→c); primeira regra que casar, nesta ordem de palavras-chave → categoria:
  `luva|mangote` → maosBracos; `oculos|protetor facial|viseira` → olhosFace; `capacete|touca|capuz` → cabeca; `auricular|abafador|plug` → auditiva; `respirador|mascara|pff` → respiratoria; `botina|bota|calcado|perneira` → pesPernas; `cinto|talabarte|trava-queda` → quedas; `avental|macacao|jaleco|vestimenta` → troncoCorpo; senão outros.
- Ícones (escolha livre do implementador, sugestão): cabeca `Icons.construction`, olhosFace `Icons.visibility_outlined`, auditiva `Icons.hearing`, respiratoria `Icons.masks_outlined`, maosBracos `Icons.back_hand_outlined`, pesPernas `Icons.hiking`, troncoCorpo `Icons.checkroom`, quedas `Icons.height`, outros `Icons.category_outlined`.

- [ ] **Step 4: Rodar e ver passar**

Run: `flutter test test/app_test.dart`
Expected: todos PASS (os testes antigos continuam passando).

- [ ] **Step 5: Commit**

```bash
git add lib/data/models.dart lib/widgets/categoria_icone.dart test/app_test.dart
git commit -m "Adiciona categoria NR-6 e alerta de CA a vencer no modelo de EPI"
```

---

### Task 2: Banco v3, dados de demonstração e filtro no repositório

**Files:**
- Modify: `lib/data/database.dart` (versão, `CREATE TABLE epis`, `onUpgrade`, `_inserirDadosDemo`)
- Modify: `lib/data/repositorios.dart` (`EpiRepositorio.listar`, linhas ~125-134)
- Test: `test/app_test.dart` (dentro de `group('Banco de dados')` + teste de migração)

**Interfaces:**
- Consumes: `CategoriaEpi`, `CategoriaEpi.sugerirPeloNome`, `Epi.categoria` (Task 1).
- Produces: `Future<List<Epi>> EpiRepositorio.listar({String busca = '', CategoriaEpi? categoria})`.

- [ ] **Step 1: Escrever os testes**

```dart
// dentro de group('Banco de dados')
test('filtra EPIs por categoria e busca', () async {
  final epis = EpiRepositorio(db);
  final maos = await epis.listar(categoria: CategoriaEpi.maosBracos);
  expect(maos.map((e) => e.nome), ['Luva nitrílica']);
  expect(await epis.listar(categoria: CategoriaEpi.maosBracos, busca: 'capacete'), isEmpty);
  expect((await epis.listar()).length, 6);
});

test('editar EPI preserva a categoria', () async {
  final epis = EpiRepositorio(db);
  final luva = (await epis.listar(busca: 'Luva')).single;
  await epis.salvar(Epi(id: luva.id, nome: luva.nome, ca: luva.ca, validadeCa: luva.validadeCa,
      estoque: 99, periodicidadeDias: luva.periodicidadeDias, categoria: luva.categoria));
  expect((await epis.listar(busca: 'Luva')).single.categoria, CategoriaEpi.maosBracos);
});

// fora do group, com arquivo temporário
test('migração 2→3 mantém EPIs e sugere categoria', () async {
  final dir = await Directory.systemTemp.createTemp('epi_mig');
  final caminho = p.join(dir.path, 'v2.db');
  final v2 = await databaseFactory.openDatabase(caminho, options: OpenDatabaseOptions(
    version: 2,
    onCreate: (d, _) async {
      await d.execute('CREATE TABLE epis (id INTEGER PRIMARY KEY AUTOINCREMENT, nome TEXT NOT NULL, ca TEXT NOT NULL, validade_ca TEXT NOT NULL, estoque INTEGER NOT NULL, periodicidade_dias INTEGER NOT NULL)');
      await d.insert('epis', {'nome': 'Luva de raspa', 'ca': '1', 'validade_ca': '2030-01-01', 'estoque': 3, 'periodicidade_dias': 30});
      await d.insert('epis', {'nome': 'Creme protetor', 'ca': '2', 'validade_ca': '2030-01-01', 'estoque': 3, 'periodicidade_dias': 30});
    },
  ));
  await v2.close();

  final db = await AppDatabase.abrir(caminho: caminho);
  final lista = await EpiRepositorio(db).listar();
  expect({for (final e in lista) e.nome: e.categoria},
      {'Creme protetor': CategoriaEpi.outros, 'Luva de raspa': CategoriaEpi.maosBracos});
  await db.close();
  await dir.delete(recursive: true);
});
```

(Imports: `dart:io`, `package:path/path.dart' as p`, `package:entregas_epi/data/models.dart`.)

- [ ] **Step 2: Rodar e ver falhar**

Run: `flutter test test/app_test.dart`
Expected: FAIL (`listar` sem parâmetro `categoria`; migração não cria a coluna).

- [ ] **Step 3: Implementar**

- `database.dart`: `_versao = 3`; `CREATE TABLE epis` ganha `categoria TEXT NOT NULL DEFAULT 'outros'`; em `onUpgrade`, `if (versaoAntiga < 3)`: `ALTER TABLE epis ADD COLUMN categoria TEXT NOT NULL DEFAULT 'outros'`, depois lê `id, nome` de todos os EPIs e faz `UPDATE` com `CategoriaEpi.sugerirPeloNome(nome).name` (em batch). Atualizar o comentário da versão (`/// v3: categoria NR-6 nos EPIs.`).
- Demo: a tupla de EPIs ganha a categoria — capacete `cabeca`, óculos `olhosFace`, protetor auricular `auditiva`, luva `maosBracos`, botina `pesPernas`, PFF2 `respiratoria`. Validades não mudam.
- `repositorios.dart`: montar `where`/`whereArgs` combinando `(nome LIKE ? OR ca LIKE ?)` e `categoria = ?` quando presentes.

- [ ] **Step 4: Rodar e ver passar**

Run: `flutter test`
Expected: todos PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/data/database.dart lib/data/repositorios.dart test/app_test.dart
git commit -m "Migra banco para v3 com categoria de EPI e filtro por categoria"
```

---

### Task 3: Telas de EPI — categoria no cadastro, chips de filtro e etiqueta de CA

**Files:**
- Modify: `lib/screens/epi_form_screen.dart`
- Modify: `lib/screens/epis_screen.dart`

**Interfaces:**
- Consumes: `CategoriaEpi`, `.rotulo`, `.icone` (`categoria_icone.dart`), `Epi.categoria`, `Epi.caVencendo`, `Epi.diasParaVencerCa`, `EpiRepositorio.listar(busca:, categoria:)`, `Etiqueta(texto, cor:)` de `lib/widgets/comuns.dart`.

- [ ] **Step 1: `epi_form_screen.dart`** — estado `late CategoriaEpi _categoria = widget.epi?.categoria ?? CategoriaEpi.outros`; `DropdownButtonFormField<CategoriaEpi>` "Categoria" logo após o campo Nome, cada item com ícone + rótulo; `_salvar` passa `categoria: _categoria`. *Opcional, decisão do implementador:* ao sair do campo Nome num EPI novo ainda em "Outros", sugerir via `sugerirPeloNome`.

- [ ] **Step 2: `epis_screen.dart`** — estado `CategoriaEpi? _categoria` (null = Todos); abaixo da busca, `SingleChildScrollView` horizontal com `ChoiceChip` "Todos" + um por categoria (com ícone); selecionar recarrega `_lista` com `listar(busca: _busca, categoria: _categoria)`. Estado vazio: com categoria selecionada, título "Nenhum EPI nesta categoria"; sem, mantém o atual.

- [ ] **Step 3: `_EpiCard`** — mostrar a categoria (ícone pequeno + rótulo) acima ou junto do texto do CA; quando `caVencendo`, `Etiqueta(epi.diasParaVencerCa == 0 ? 'CA vence hoje' : 'CA vence em ${epi.diasParaVencerCa} dias', cor: HcColors.amber)` (singular "1 dia"); a etiqueta vermelha "CA vencido" continua.

- [ ] **Step 4: Verificar**

Run: `flutter analyze` → `No issues found!`; `flutter test` → todos PASS.
Manual (emulador): criar um EPI com validade daqui a 10 dias → card mostra "CA VENCE EM 10 DIAS"; chips filtram; chip + busca sem resultado mostra "Nenhum EPI nesta categoria"; editar e salvar mantém a categoria.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/epi_form_screen.dart lib/screens/epis_screen.dart
git commit -m "Adiciona categoria e filtro na aba EPIs e etiqueta de CA a vencer"
```

---

### Task 4: Painel e Nova entrega

**Files:**
- Modify: `lib/screens/painel_screen.dart`
- Modify: `lib/screens/entrega_form_screen.dart` (bloco `Card` da etapa 2, linhas ~195-212)

**Interfaces:**
- Consumes: `alertasCa(List<Epi>)`, `Epi.caVencido`, `Epi.caVencendo`, `Epi.categoria`, `CategoriaEpi.rotulo`, `EpiFormScreen(epi:)`, `widget.onAbrir`.

- [ ] **Step 1: Painel — indicador** — `_Indicador` "CAs vencidos ou a vencer" com valor `alertasCa(d.epis).length`; cor `HcColors.danger` se algum `caVencido`, `HcColors.amber` se só a vencer, `HcColors.success` se nenhum.

- [ ] **Step 2: Painel — seção** — após "Trocas previstas", `Eyebrow('CAs vencendo · próximos 30 dias')`; vazio → `_CardTexto('Nenhum CA vencido ou a vencer nos próximos 30 dias.')`; senão `Card` com `ListTile` por EPI de `alertasCa(d.epis)`: ícone `error_outline` vermelho (vencido) ou `schedule` âmbar, título nome, subtítulo `CA ${e.ca}`, trailing `Venceu\n dd/mm/aaaa` / `Vence\n dd/mm/aaaa` (mesmo estilo das trocas), `onTap` → `widget.onAbrir(EpiFormScreen(epi: e))`. Mostrar todos (a lista é curta).

- [ ] **Step 3: Nova entrega — agrupar** — no `Card` da etapa 2, agrupar `epis` por `categoria` na ordem de `CategoriaEpi.values`, pulando categorias vazias; antes de cada grupo, um cabeçalho pequeno com o rótulo (estilo `Eyebrow` ou `bodySmall` em negrito, com padding 14). `_LinhaEpi` e as regras de bloqueio não mudam.

- [ ] **Step 4: Verificar**

Run: `flutter analyze` → `No issues found!`; `flutter test` → todos PASS.
Manual: com os dados de demonstração, o Painel mostra o respirador PFF2 (CA vencido em 01/10/2026) na seção nova e o indicador vermelho com 1; tocar abre a edição do EPI; Nova entrega mostra os EPIs sob "Cabeça", "Olhos e face" etc.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/painel_screen.dart lib/screens/entrega_form_screen.dart
git commit -m "Mostra CAs a vencer no Painel e agrupa EPIs por categoria na entrega"
```
