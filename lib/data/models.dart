import 'dart:typed_data';

/// Usuário do app (técnico de segurança / responsável pela entrega).
class Usuario {
  final int? id;
  final String nome;
  final String email;
  final String senhaHash;

  const Usuario({
    this.id,
    required this.nome,
    required this.email,
    required this.senhaHash,
  });

  factory Usuario.fromMap(Map<String, Object?> m) => Usuario(
    id: m['id'] as int,
    nome: m['nome'] as String,
    email: m['email'] as String,
    senhaHash: m['senha_hash'] as String,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    'email': email,
    'senha_hash': senhaHash,
  };
}

class Colaborador {
  final int? id;
  final String nome;
  final String cpf;
  final String matricula;
  final String setor;
  final String funcao;
  final bool ativo;

  const Colaborador({
    this.id,
    required this.nome,
    required this.cpf,
    required this.matricula,
    required this.setor,
    required this.funcao,
    this.ativo = true,
  });

  String get iniciais {
    final partes = nome.trim().split(RegExp(r'\s+'));
    if (partes.isEmpty || partes.first.isEmpty) return '?';
    final primeira = partes.first[0];
    final ultima = partes.length > 1 ? partes.last[0] : '';
    return (primeira + ultima).toUpperCase();
  }

  factory Colaborador.fromMap(Map<String, Object?> m) => Colaborador(
    id: m['id'] as int,
    nome: m['nome'] as String,
    cpf: m['cpf'] as String,
    matricula: m['matricula'] as String,
    setor: m['setor'] as String,
    funcao: m['funcao'] as String,
    ativo: (m['ativo'] as int) == 1,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    'cpf': cpf,
    'matricula': matricula,
    'setor': setor,
    'funcao': funcao,
    'ativo': ativo ? 1 : 0,
  };
}

/// Grupos de EPI do anexo I da NR-6. Gravado no banco pelo [name].
enum CategoriaEpi {
  cabeca('Cabeça'),
  olhosFace('Olhos e face'),
  auditiva('Auditiva'),
  respiratoria('Respiratória'),
  maosBracos('Mãos e braços'),
  pesPernas('Pés e pernas'),
  troncoCorpo('Tronco e corpo'),
  quedas('Contra quedas'),
  outros('Outros');

  final String rotulo;
  const CategoriaEpi(this.rotulo);

  /// Valor nulo ou desconhecido vira [outros].
  static CategoriaEpi fromNome(String? nome) => CategoriaEpi.values.firstWhere(
    (c) => c.name == nome,
    orElse: () => CategoriaEpi.outros,
  );

  // A ordem importa: a primeira regra que casar vence. "Capacete com viseira"
  // é cabeça, e "máscara de solda" é proteção dos olhos e face (NR-6).
  static const _palavrasChave = [
    (['luva', 'mangote'], maosBracos),
    (['capacete', 'touca', 'capuz'], cabeca),
    (['oculos', 'protetor facial', 'viseira', 'solda'], olhosFace),
    (['auricular', 'abafador', 'plug'], auditiva),
    (['respirador', 'mascara', 'pff'], respiratoria),
    (['botina', 'bota', 'calcado', 'perneira'], pesPernas),
    (['cinto', 'talabarte', 'trava-queda'], quedas),
    (['avental', 'macacao', 'jaleco', 'vestimenta'], troncoCorpo),
  ];

  /// Sugere a categoria pelo nome do EPI (sem diferenciar maiúsculas/acentos).
  static CategoriaEpi sugerirPeloNome(String nomeEpi) {
    final n = _semAcento(nomeEpi.toLowerCase());
    // Casa só no início de palavra: "bota" pega "botas", mas não "abotoado".
    bool temPalavra(String p) => RegExp('(^|[^a-z0-9])$p').hasMatch(n);
    for (final (palavras, categoria) in _palavrasChave) {
      if (palavras.any(temPalavra)) return categoria;
    }
    return outros;
  }

  static String _semAcento(String s) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const para = 'aaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = de.indexOf(ch);
      b.write(i < 0 ? ch : para[i]);
    }
    return b.toString();
  }
}

/// Equipamento de Proteção Individual. [ca] é o Certificado de Aprovação
/// emitido pelo Ministério do Trabalho; [periodicidadeDias] é o intervalo
/// recomendado de troca.
class Epi {
  final int? id;
  final String nome;
  final String ca;
  final DateTime validadeCa;
  final int estoque;
  final int periodicidadeDias;
  final CategoriaEpi categoria;

  const Epi({
    this.id,
    required this.nome,
    required this.ca,
    required this.validadeCa,
    required this.estoque,
    required this.periodicidadeDias,
    this.categoria = CategoriaEpi.outros,
  });

  bool get caVencido => validadeCa.isBefore(_hoje());

  /// Dias de calendário até a validade do CA (negativo se já venceu).
  int get diasParaVencerCa {
    final h = DateTime.now();
    return DateTime.utc(
      validadeCa.year,
      validadeCa.month,
      validadeCa.day,
    ).difference(DateTime.utc(h.year, h.month, h.day)).inDays;
  }

  /// CA ainda válido, mas vencendo nos próximos 30 dias.
  bool get caVencendo => !caVencido && diasParaVencerCa <= 30;
  bool get estoqueBaixo => estoque <= 5;

  factory Epi.fromMap(Map<String, Object?> m) => Epi(
    id: m['id'] as int,
    nome: m['nome'] as String,
    ca: m['ca'] as String,
    validadeCa: DateTime.parse(m['validade_ca'] as String),
    estoque: m['estoque'] as int,
    periodicidadeDias: m['periodicidade_dias'] as int,
    categoria: CategoriaEpi.fromNome(m['categoria'] as String?),
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'nome': nome,
    'ca': ca,
    'validade_ca': _isoDate(validadeCa),
    'estoque': estoque,
    'periodicidade_dias': periodicidadeDias,
    'categoria': categoria.name,
  };
}

/// EPIs com CA vencido ou vencendo em até 30 dias, do mais urgente ao menos.
List<Epi> alertasCa(List<Epi> epis) =>
    epis.where((e) => e.caVencido || e.caVencendo).toList()
      ..sort((a, b) => a.validadeCa.compareTo(b.validadeCa));

class EntregaItem {
  final int epiId;
  final String epiNome;
  final String epiCa;
  final int quantidade;
  final int periodicidadeDias;

  const EntregaItem({
    required this.epiId,
    required this.epiNome,
    required this.epiCa,
    required this.quantidade,
    required this.periodicidadeDias,
  });
}

/// Entrega já registrada, com os nomes resolvidos para exibição.
class Entrega {
  final int id;
  final int colaboradorId;
  final String colaboradorNome;
  final String colaboradorSetor;
  final String responsavelNome;
  final DateTime data;
  final String observacao;
  final List<EntregaItem> itens;

  /// Foto do colaborador recebendo os EPIs (comprovante de registro).
  final Uint8List? foto;

  const Entrega({
    required this.id,
    required this.colaboradorId,
    required this.colaboradorNome,
    required this.colaboradorSetor,
    required this.responsavelNome,
    required this.data,
    required this.observacao,
    required this.itens,
    this.foto,
  });

  int get totalItens => itens.fold(0, (s, i) => s + i.quantidade);
}

/// Troca de EPI prevista para um colaborador, calculada a partir da última
/// entrega de cada EPI somada à periodicidade.
class TrocaPrevista {
  final String colaboradorNome;
  final int colaboradorId;
  final String epiNome;
  final DateTime vencimento;

  const TrocaPrevista({
    required this.colaboradorNome,
    required this.colaboradorId,
    required this.epiNome,
    required this.vencimento,
  });

  bool get vencida => vencimento.isBefore(_hoje());
}

DateTime _hoje() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
