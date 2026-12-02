import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../utils.dart';
import '../widgets.dart';

class TurmaDetalheScreen extends StatefulWidget {
  final String turmaId;
  const TurmaDetalheScreen({super.key, required this.turmaId});

  @override
  State<TurmaDetalheScreen> createState() => _TurmaDetalheScreenState();
}

class _TurmaDetalheScreenState extends State<TurmaDetalheScreen> {
  DateTime _data = DateTime.now();
  Set<String> _presentes = {};
  final _novoAluno = TextEditingController();
  final _diarioCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();
  String? _modelo;
  DateTime _dataEvento = DateTime.now().add(const Duration(days: 1));

  Turma? get _turma => AppState.instance.turmaPorId(widget.turmaId);

  @override
  void initState() {
    super.initState();
    _carregarData();
  }

  @override
  void dispose() {
    _novoAluno.dispose();
    _diarioCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  /// Carrega a chamada salva do dia; se não houver, todos começam presentes.
  void _carregarData() {
    final t = _turma;
    if (t == null) return;
    final salvo = t.chamadas[isoData(_data)];
    _presentes = salvo != null ? salvo.toSet() : t.alunos.toSet();
    _diarioCtrl.text = t.diario[isoData(_data)] ?? '';
  }

  void _mudarData(DateTime d) {
    setState(() {
      _data = d;
      _carregarData();
    });
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) _mudarData(d);
  }

  void _addAluno(Turma t) {
    final nome = _novoAluno.text.trim();
    if (nome.isEmpty) return;
    final ok = AppState.instance.addAluno(t.id, nome);
    if (ok) {
      setState(() => _presentes.add(nome));
      _novoAluno.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Esse aluno já está na turma.')));
    }
  }

  void _salvar(Turma t) {
    final lista = _presentes.where(t.alunos.contains).toList();
    AppState.instance.salvarChamada(t.id, isoData(_data), lista);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'Chamada de ${fmtData(_data)} salva: ${lista.length}/${t.alunos.length} presentes.')));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final t = _turma;
        if (t == null) {
          return const Scaffold(body: Center(child: Text('Turma não encontrada.')));
        }
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: gradientAppBar(
              t.nome,
              bottom: const TabBar(
                isScrollable: true,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: Colors.white,
                tabs: [
                  Tab(icon: Icon(Icons.fact_check), text: 'Chamada'),
                  Tab(icon: Icon(Icons.groups), text: 'Alunos'),
                  Tab(icon: Icon(Icons.menu_book), text: 'Diário'),
                  Tab(icon: Icon(Icons.forum), text: 'Pais'),
                ],
              ),
            ),
            body: TabBarView(children: [
              _abaChamada(t),
              _abaAlunos(t),
              _abaDiario(t),
              _abaPais(t),
            ]),
          ),
        );
      },
    );
  }

  Widget _abaChamada(Turma t) {
    if (t.alunos.isEmpty) {
      return const EmptyState(
          icone: Icons.person_add,
          titulo: 'Sem alunos',
          subtitulo: 'Cadastre os alunos na aba "Alunos" para fazer a chamada.');
    }
    final total = t.alunos.length;
    final pres = _presentes.where(t.alunos.contains).length;
    final salva = t.chamadas.containsKey(isoData(_data));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
          child: Row(
            children: [
              IconButton(
                  onPressed: () => _mudarData(
                      DateTime(_data.year, _data.month, _data.day - 1)),
                  icon: const Icon(Icons.chevron_left)),
              Expanded(
                child: TextButton.icon(
                  onPressed: _escolherData,
                  icon: const Icon(Icons.calendar_today, size: 18),
                  label: Text(dataExtensa(_data)),
                ),
              ),
              IconButton(
                  onPressed: () => _mudarData(
                      DateTime(_data.year, _data.month, _data.day + 1)),
                  icon: const Icon(Icons.chevron_right)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: AppCard(
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: total == 0 ? 0 : pres / total),
                  duration: const Duration(milliseconds: 400),
                  builder: (_, v, __) => SizedBox(
                    width: 56,
                    height: 56,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: CircularProgressIndicator(
                              value: v,
                              strokeWidth: 6,
                              color: Colors.green,
                              backgroundColor: Colors.red.withAlpha(40)),
                        ),
                        Text('${(v * 100).round()}%',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$pres presentes • ${total - pres} ausentes',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(salva ? '✔ Chamada já salva neste dia' : 'Ainda não salva',
                          style: TextStyle(
                              fontSize: 12,
                              color: salva ? Colors.green : Colors.black54)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _presentes = t.alunos.toSet()),
                  icon: const Icon(Icons.done_all),
                  label: const Text('Todos presentes'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _presentes = {}),
                  icon: const Icon(Icons.close),
                  label: const Text('Todos ausentes'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            itemCount: t.alunos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final nome = t.alunos[i];
              final presente = _presentes.contains(nome);
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: presente
                      ? Colors.green.withAlpha(35)
                      : Colors.red.withAlpha(28),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: presente
                          ? Colors.green.withAlpha(90)
                          : Colors.red.withAlpha(70)),
                ),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  onTap: () => setState(() {
                    presente ? _presentes.remove(nome) : _presentes.add(nome);
                  }),
                  leading: CircleAvatar(
                    backgroundColor: presente ? Colors.green : Colors.red,
                    foregroundColor: Colors.white,
                    child: Text(nome[0].toUpperCase()),
                  ),
                  title: Text(nome,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(presente ? 'Presente' : 'Ausente'),
                  trailing: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      presente ? Icons.check_circle : Icons.cancel,
                      key: ValueKey(presente),
                      color: presente ? Colors.green : Colors.red,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _salvar(t),
                icon: const Icon(Icons.save),
                label: const Text('Salvar chamada'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _relatorioFrequencia(Turma t) {
    final total = t.totalChamadas;
    final b = StringBuffer()
      ..writeln('Relatório de frequência - ${t.nome}'
          '${t.disciplina.isEmpty ? '' : ' (${t.disciplina})'}')
      ..writeln('Chamadas realizadas: $total')
      ..writeln();
    for (final nome in t.alunos) {
      final p = t.presencasAluno(nome);
      final pct = total == 0 ? 0 : (p * 100 / total).round();
      b.writeln('- $nome: $p/$total presenças ($pct%)');
    }
    return b.toString();
  }

  Widget _abaAlunos(Turma t) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _novoAluno,
                  textCapitalization: TextCapitalization.words,
                  onSubmitted: (_) => _addAluno(t),
                  decoration: InputDecoration(
                    labelText: 'Nome do novo aluno',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                  onPressed: () => _addAluno(t), icon: const Icon(Icons.add)),
            ],
          ),
        ),
        if (t.alunos.isNotEmpty && t.totalChamadas > 0)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                      ClipboardData(text: _relatorioFrequencia(t)));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Relatório copiado! Cole no e-mail ou no sistema da escola.')));
                },
                icon: const Icon(Icons.copy),
                label: const Text('Copiar relatório de frequência'),
              ),
            ),
          ),
        Expanded(
          child: t.alunos.isEmpty
              ? const EmptyState(
                  icone: Icons.person_add,
                  titulo: 'Nenhum aluno',
                  subtitulo: 'Digite o nome acima e toque em + para adicionar.')
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: t.alunos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final nome = t.alunos[i];
                    final total = t.totalChamadas;
                    final p = t.presencasAluno(nome);
                    final pct = total == 0 ? 0 : (p * 100 / total).round();
                    return Dismissible(
                      key: ValueKey('aluno_$nome'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(16)),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) {
                        AppState.instance.removeAluno(t.id, nome);
                        setState(() => _presentes.remove(nome));
                      },
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  kPaleta[nome.hashCode.abs() % kPaleta.length],
                              foregroundColor: Colors.white,
                              child: Text(nome[0].toUpperCase()),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(nome,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                      total == 0
                                          ? 'Sem chamadas ainda'
                                          : 'Frequência: $pct% ($p/$total)',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: total > 0 && pct < 75
                                              ? Colors.red
                                              : Colors.black54)),
                                ],
                              ),
                            ),
                            const Icon(Icons.swipe_left,
                                size: 18, color: Colors.black26),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _linhaData() {
    return Row(
      children: [
        IconButton(
            onPressed: () =>
                _mudarData(DateTime(_data.year, _data.month, _data.day - 1)),
            icon: const Icon(Icons.chevron_left)),
        Expanded(
          child: TextButton.icon(
            onPressed: _escolherData,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(dataExtensa(_data)),
          ),
        ),
        IconButton(
            onPressed: () =>
                _mudarData(DateTime(_data.year, _data.month, _data.day + 1)),
            icon: const Icon(Icons.chevron_right)),
      ],
    );
  }

  /// Diário de classe: registro do conteúdo de cada aula.
  Widget _abaDiario(Turma t) {
    final datas = t.diario.keys.toList()..sort((a, b) => b.compareTo(a));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _linhaData(),
        const SizedBox(height: 8),
        TextField(
          controller: _diarioCtrl,
          minLines: 4,
          maxLines: 8,
          decoration: InputDecoration(
            labelText: 'O que foi trabalhado nesta aula?',
            alignLabelWithHint: true,
            filled: true,
            fillColor: Colors.white,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () {
            AppState.instance.salvarDiario(t.id, isoData(_data), _diarioCtrl.text);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Diário de ${fmtData(_data)} salvo.')));
          },
          icon: const Icon(Icons.save),
          label: const Text('Salvar registro da aula'),
        ),
        const SizedBox(height: 20),
        const Text('Registros anteriores',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (datas.isEmpty)
          const Text('Nenhum registro ainda.',
              style: TextStyle(color: Colors.black54))
        else
          for (final d in datas)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                onTap: () => _mudarData(DateTime.parse(d)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fmtData(DateTime.parse(d)),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: Colors.indigo)),
                    const SizedBox(height: 4),
                    Text(t.diario[d]!, maxLines: 3, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
      ],
    );
  }

  String _textoModelo(String tipo, Turma t) {
    final data = fmtData(_dataEvento);
    final disc = t.disciplina.isEmpty ? '' : ' de ${t.disciplina}';
    switch (tipo) {
      case 'Reunião de pais':
        return 'Prezados responsáveis da turma ${t.nome},\n\n'
            'Convidamos para a reunião de pais no dia $data. '
            'Sua presença é muito importante.\n\nAtenciosamente,\nProfessor(a)';
      case 'Aviso de prova':
        return 'Prezados responsáveis da turma ${t.nome},\n\n'
            'Informamos que a avaliação$disc será realizada no dia $data. '
            'Pedimos que incentivem os estudos em casa.\n\nAtenciosamente,\nProfessor(a)';
      case 'Entrega de atividade':
        return 'Prezados responsáveis da turma ${t.nome},\n\n'
            'Lembramos que a atividade$disc deve ser entregue até $data.\n\n'
            'Atenciosamente,\nProfessor(a)';
      default:
        return 'Prezados responsáveis,\n\n'
            'Gostaríamos de conversar sobre as faltas do(a) aluno(a) ______ '
            'na turma ${t.nome}. Podemos agendar um horário?\n\n'
            'Atenciosamente,\nProfessor(a)';
    }
  }

  /// Comunicados rápidos para os pais (modelos prontos, copiar e enviar).
  Widget _abaPais(Turma t) {
    const modelos = [
      'Reunião de pais',
      'Aviso de prova',
      'Entrega de atividade',
      'Faltas do aluno'
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Escolha um modelo',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final m in modelos)
              ChoiceChip(
                label: Text(m),
                selected: _modelo == m,
                onSelected: (_) => setState(() {
                  _modelo = m;
                  _msgCtrl.text = _textoModelo(m, t);
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _dataEvento,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (d != null) {
              setState(() {
                _dataEvento = d;
                if (_modelo != null) _msgCtrl.text = _textoModelo(_modelo!, t);
              });
            }
          },
          icon: const Icon(Icons.event),
          label: Text('Data do evento: ${fmtData(_dataEvento)}'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _msgCtrl,
          minLines: 8,
          maxLines: 14,
          decoration: InputDecoration(
            hintText: 'A mensagem aparece aqui. Você pode editar antes de copiar.',
            filled: true,
            fillColor: Colors.white,
            border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () async {
            if (_msgCtrl.text.trim().isEmpty) return;
            await Clipboard.setData(ClipboardData(text: _msgCtrl.text));
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Mensagem copiada! Cole no WhatsApp ou e-mail.')));
          },
          icon: const Icon(Icons.copy),
          label: const Text('Copiar mensagem'),
        ),
      ],
    );
  }
}
