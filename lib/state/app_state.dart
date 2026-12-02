import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';

/// Estado global do app. Os dados ficam salvos no aparelho (SharedPreferences).
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  final List<Turma> turmas = [];
  final List<Lembrete> lembretes = [];
  final List<Escola> escolas = [];
  final List<Leitura> leituras = [];

  String _id() => DateTime.now().microsecondsSinceEpoch.toString();

  int get totalAlunos => turmas.fold(0, (a, t) => a + t.alunos.length);

  List<Lembrete> get pendentes {
    final l = lembretes.where((e) => !e.concluido).toList();
    l.sort((a, b) => a.data.compareTo(b.data));
    return l;
  }

  Turma? turmaPorId(String id) {
    for (final t in turmas) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> carregar() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final raw = sp.getString('dados');
      if (raw != null) {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        turmas
          ..clear()
          ..addAll((m['turmas'] as List)
              .map((e) => Turma.fromJson(e as Map<String, dynamic>)));
        lembretes
          ..clear()
          ..addAll((m['lembretes'] as List)
              .map((e) => Lembrete.fromJson(e as Map<String, dynamic>)));
        escolas
          ..clear()
          ..addAll((m['escolas'] as List)
              .map((e) => Escola.fromJson(e as Map<String, dynamic>)));
        leituras
          ..clear()
          ..addAll(((m['leituras'] ?? []) as List)
              .map((e) => Leitura.fromJson(e as Map<String, dynamic>)));
      }
    } catch (_) {
      // dados corrompidos: começa vazio
    }
    notifyListeners();
  }

  Future<void> _salvar() async {
    notifyListeners();
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setString(
          'dados',
          jsonEncode({
            'turmas': turmas.map((e) => e.toJson()).toList(),
            'lembretes': lembretes.map((e) => e.toJson()).toList(),
            'escolas': escolas.map((e) => e.toJson()).toList(),
            'leituras': leituras.map((e) => e.toJson()).toList(),
          }));
    } catch (_) {}
  }

  // ----- Turmas -----
  void addTurma(String nome, String disciplina) {
    turmas.add(Turma(id: _id(), nome: nome, disciplina: disciplina));
    _salvar();
  }

  void removeTurma(String id) {
    turmas.removeWhere((t) => t.id == id);
    _salvar();
  }

  bool addAluno(String turmaId, String nome) {
    final t = turmaPorId(turmaId);
    if (t == null) return false;
    if (t.alunos.any((a) => a.toLowerCase() == nome.toLowerCase())) {
      return false;
    }
    t.alunos.add(nome);
    t.alunos.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    _salvar();
    return true;
  }

  void removeAluno(String turmaId, String nome) {
    turmaPorId(turmaId)?.alunos.remove(nome);
    _salvar();
  }

  void salvarChamada(String turmaId, String dataIso, List<String> presentes) {
    turmaPorId(turmaId)?.chamadas[dataIso] = presentes;
    _salvar();
  }

  // ----- Lembretes -----
  void addLembrete(String titulo, String tipo, DateTime data, String? turma) {
    lembretes.add(Lembrete(
        id: _id(), titulo: titulo, tipo: tipo, data: data, turma: turma));
    _salvar();
  }

  void restaurarLembrete(Lembrete l) {
    lembretes.add(l);
    _salvar();
  }

  void toggleLembrete(String id) {
    for (final l in lembretes) {
      if (l.id == id) l.concluido = !l.concluido;
    }
    _salvar();
  }

  void removeLembrete(String id) {
    lembretes.removeWhere((l) => l.id == id);
    _salvar();
  }

  // ----- Escolas -----
  void addEscola(Escola e) {
    escolas.add(e);
    _salvar();
  }

  void removeEscola(Escola e) {
    escolas.remove(e);
    _salvar();
  }

  // ----- Diário de classe -----
  void salvarDiario(String turmaId, String dataIso, String texto) {
    final t = turmaPorId(turmaId);
    if (t == null) return;
    if (texto.trim().isEmpty) {
      t.diario.remove(dataIso);
    } else {
      t.diario[dataIso] = texto.trim();
    }
    _salvar();
  }

  // ----- Materiais / leituras salvas -----
  bool leituraSalva(String titulo) => leituras.any((l) => l.titulo == titulo);

  void alternarLeitura(Leitura l) {
    if (leituraSalva(l.titulo)) {
      leituras.removeWhere((x) => x.titulo == l.titulo);
    } else {
      leituras.add(l);
    }
    _salvar();
  }
}
