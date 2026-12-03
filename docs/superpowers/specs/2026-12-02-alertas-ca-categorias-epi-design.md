# Alertas de CA a vencer e categorias de EPI — design

Data: 2026-12-02 · Tamanho: mudança pequena

## Por quê

Testando o app, faltou: (1) ser avisado **antes** de um CA vencer, não só depois; (2) organizar os
EPIs por tipo (luvas, óculos…) e filtrar a lista por tipo. A data prevista de troca por
periodicidade já existe (comprovante da entrega e "Trocas previstas · próximos 15 dias" no
Painel) e **fica como está**.

## Objetivos

- Avisar dentro do app sobre CAs vencidos ou que vencem em até **30 dias**.
- Categorizar cada EPI numa lista fixa baseada nos grupos do anexo I da NR-6.
- Filtrar a aba EPIs por categoria, combinável com a busca por texto.

## Fora do escopo

- Notificações do sistema (push / com o app fechado).
- Mudar a antecedência das trocas (continua 15 dias).
- Categorias cadastráveis pelo usuário.
- Filtros novos em Entregas ou Colaboradores.

## Abordagens consideradas

- **Categoria como `TEXT` com o nome do enum** (escolhida): legível no banco e estável mesmo se o
  enum for reordenado.
- Categoria como inteiro (índice do enum): ilegível e frágil a reordenação. Descartada.
- Tabela `categorias`: só serviria para categorias cadastráveis, que ficaram fora. Descartada.
- Alerta de CA calculado em Dart sobre a lista de EPIs que o Painel já carrega (escolhida) em vez
  de uma consulta SQL dedicada, que seria uma ida extra ao banco.

## Design

**Modelo (`lib/data/models.dart`)**
- `enum CategoriaEpi { cabeca, olhosFace, auditiva, respiratoria, maosBracos, pesPernas,
  troncoCorpo, quedas, outros }`, cada valor com `rotulo` (ex.: "Mãos e braços") e `icone`.
- `Epi` ganha `categoria` (padrão `outros`), lida/gravada em `fromMap`/`toMap`.
- `Epi.diasParaVencerCa` (dias inteiros de hoje até `validadeCa`) e
  `Epi.caVencendo` = não vencido e `diasParaVencerCa <= 30`.

**Banco (`lib/data/database.dart`)**
- Versão 3: `ALTER TABLE epis ADD COLUMN categoria TEXT NOT NULL DEFAULT 'outros'`; o
  `CREATE TABLE` de instalações novas já inclui a coluna.
- Dados de demonstração recebem a categoria certa (capacete → cabeça, óculos → olhos e face,
  protetor auricular → auditiva, luva → mãos e braços, botina → pés e pernas, PFF2 → respiratória).
- *Decisão minha:* na migração 2→3, além do padrão `outros`, os EPIs existentes são categorizados
  por palavra-chave no nome (luva, óculos, capacete, auricular/abafador, respirador/máscara/PFF,
  botina/bota/calçado, cinto/talabarte, avental/macacão). Assim o banco que já está no emulador
  não fica todo em "Outros". O que não casar fica em "Outros".

**Repositório (`lib/data/repositorios.dart`)**
- `EpiRepositorio.listar({String busca = '', CategoriaEpi? categoria})` filtra no SQL.

**Telas**
- `epi_form_screen.dart`: campo "Categoria" (dropdown com ícone e rótulo).
- `epis_screen.dart`: fileira horizontal de chips abaixo da busca — "Todos" + as 9 categorias;
  o card mostra a categoria e a etiqueta âmbar **"CA vence em N dias"** ("CA vence hoje" no dia),
  além da vermelha "CA vencido" que já existe.
- `painel_screen.dart`: card "CAs vencidos" vira **"CAs vencidos ou a vencer"** (vermelho se
  houver vencido, âmbar se só a vencer, verde se nenhum); nova seção
  **"CAs vencendo · próximos 30 dias"** abaixo das trocas previstas, listando vencidos primeiro e
  depois por data, com nome, CA e "venceu/vence dd/mm"; tocar abre o EPI para edição.
- `entrega_form_screen.dart`: lista de EPIs agrupada por categoria, com subtítulos; regras de
  bloqueio (CA vencido, sem estoque) inalteradas.

**Testes**
- `diasParaVencerCa`/`caVencendo` nos limites (vencido, hoje, 30 dias, 31 dias).
- `listar` filtrando por categoria e por categoria + busca.
- Migração 2→3 preserva os dados e categoriza por palavra-chave.

## Deixado para quem implementar

Ícones exatos de cada categoria, espaçamentos e textos de estado vazio do filtro
("Nenhum EPI nesta categoria").
