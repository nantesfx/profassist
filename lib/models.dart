class Turma {
  final String id;
  String nome;
  String disciplina;
  List<String> alunos;
  Map<String, List<String>> chamadas; // data (yyyy-MM-dd) -> presentes
  Map<String, String> diario; // data (yyyy-MM-dd) -> registro da aula

  Turma({
    required this.id,
    required this.nome,
    this.disciplina = '',
    List<String>? alunos,
    Map<String, List<String>>? chamadas,
    Map<String, String>? diario,
  })  : alunos = alunos ?? [],
        chamadas = chamadas ?? {},
        diario = diario ?? {};

  int get totalChamadas => chamadas.length;

  int presencasAluno(String nome) =>
      chamadas.values.where((l) => l.contains(nome)).length;

  bool get temChamada => chamadas.isNotEmpty && alunos.isNotEmpty;

  double get frequenciaMedia {
    if (!temChamada) return 0;
    var total = 0;
    var presencas = 0;
    chamadas.forEach((_, presentes) {
      total += alunos.length;
      presencas += presentes.where(alunos.contains).length;
    });
    return total == 0 ? 0 : presencas / total;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'disciplina': disciplina,
        'alunos': alunos,
        'chamadas': chamadas,
        'diario': diario,
      };

  factory Turma.fromJson(Map<String, dynamic> j) => Turma(
        id: j['id'] as String,
        nome: j['nome'] as String,
        disciplina: (j['disciplina'] ?? '') as String,
        alunos: List<String>.from(j['alunos'] as List),
        chamadas: (j['chamadas'] as Map).map((k, v) =>
            MapEntry(k as String, List<String>.from(v as List))),
        diario: Map<String, String>.from((j['diario'] ?? {}) as Map),
      );
}

class Lembrete {
  final String id;
  String titulo;
  String tipo;
  DateTime data;
  String? turma;
  bool concluido;

  Lembrete({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.data,
    this.turma,
    this.concluido = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'tipo': tipo,
        'data': data.toIso8601String(),
        'turma': turma,
        'concluido': concluido,
      };

  factory Lembrete.fromJson(Map<String, dynamic> j) => Lembrete(
        id: j['id'] as String,
        titulo: j['titulo'] as String,
        tipo: j['tipo'] as String,
        data: DateTime.parse(j['data'] as String),
        turma: j['turma'] as String?,
        concluido: (j['concluido'] ?? false) as bool,
      );
}

class Escola {
  final String nome;
  final String endereco;
  Escola({required this.nome, required this.endereco});

  Map<String, dynamic> toJson() => {'nome': nome, 'endereco': endereco};
  factory Escola.fromJson(Map<String, dynamic> j) =>
      Escola(nome: j['nome'] as String, endereco: j['endereco'] as String);
}

/// Livro/material salvo pelo professor para consultar depois.
class Leitura {
  final String titulo;
  final String autores;
  final String ano;
  Leitura({required this.titulo, required this.autores, this.ano = ''});

  Map<String, dynamic> toJson() =>
      {'titulo': titulo, 'autores': autores, 'ano': ano};
  factory Leitura.fromJson(Map<String, dynamic> j) => Leitura(
      titulo: j['titulo'] as String,
      autores: (j['autores'] ?? '') as String,
      ano: (j['ano'] ?? '') as String);
}
