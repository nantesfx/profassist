import 'package:flutter/material.dart';
import '../models.dart';
import '../state/app_state.dart';
import '../utils.dart';
import '../widgets.dart';

enum _Filtro { pendentes, concluidos, todos }

class LembretesScreen extends StatefulWidget {
  const LembretesScreen({super.key});

  @override
  State<LembretesScreen> createState() => _LembretesScreenState();
}

class _LembretesScreenState extends State<LembretesScreen> {
  _Filtro _filtro = _Filtro.pendentes;

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final lista = s.lembretes.where((l) {
          if (_filtro == _Filtro.pendentes) return !l.concluido;
          if (_filtro == _Filtro.concluidos) return l.concluido;
          return true;
        }).toList()
          ..sort((a, b) => a.data.compareTo(b.data));

        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => abrirNovoLembrete(context),
            icon: const Icon(Icons.add_alert),
            label: const Text('Novo lembrete'),
          ),
          body: Column(
            children: [
              PageHeader(
                  titulo: 'Lembretes',
                  subtitulo: '${s.pendentes.length} pendentes'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: [
                    for (final f in _Filtro.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(f == _Filtro.pendentes
                              ? 'Pendentes'
                              : f == _Filtro.concluidos
                                  ? 'Concluídos'
                                  : 'Todos'),
                          selected: _filtro == f,
                          onSelected: (_) => setState(() => _filtro = f),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: lista.isEmpty
                    ? const EmptyState(
                        icone: Icons.notifications_none,
                        titulo: 'Nada por aqui',
                        subtitulo:
                            'Crie lembretes de provas, entregas e reuniões para não esquecer nada.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                        itemCount: lista.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => _item(context, s, lista[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _item(BuildContext context, AppState s, Lembrete l) {
    final atrasado = !l.concluido && diasAte(l.data) < 0;
    return Dismissible(
      key: ValueKey(l.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
            color: Colors.red, borderRadius: BorderRadius.circular(20)),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        s.removeLembrete(l.id);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Lembrete removido'),
          action: SnackBarAction(
              label: 'Desfazer', onPressed: () => s.restaurarLembrete(l)),
        ));
      },
      child: AppCard(
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: tipoCor(l.tipo).withAlpha(30),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(tipoIcone(l.tipo), color: tipoCor(l.tipo)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: l.concluido ? Colors.black38 : Colors.black87,
                      decoration:
                          l.concluido ? TextDecoration.lineThrough : null,
                    ),
                    child: Text(l.titulo),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l.tipo} • ${relativo(l.data)} • ${fmtData(l.data)}'
                    '${l.turma != null ? ' • ${l.turma}' : ''}',
                    style: TextStyle(
                        fontSize: 12,
                        color: atrasado ? Colors.red : Colors.black54),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: l.concluido,
              shape: const CircleBorder(),
              onChanged: (_) => s.toggleLembrete(l.id),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> abrirNovoLembrete(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => const _NovoLembreteSheet(),
  );
}

class _NovoLembreteSheet extends StatefulWidget {
  const _NovoLembreteSheet();

  @override
  State<_NovoLembreteSheet> createState() => _NovoLembreteSheetState();
}

class _NovoLembreteSheetState extends State<_NovoLembreteSheet> {
  final _titulo = TextEditingController();
  String _tipo = 'Prova';
  DateTime _data = DateTime.now().add(const Duration(days: 1));
  String? _turma;
  String? _erro;

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _data = d);
  }

  void _salvar() {
    if (_titulo.text.trim().isEmpty) {
      setState(() => _erro = 'Dê um título ao lembrete.');
      return;
    }
    AppState.instance
        .addLembrete(_titulo.text.trim(), _tipo, _data, _turma);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final turmas = AppState.instance.turmas;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Novo lembrete',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _titulo,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Título (ex.: Prova de frações)',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Tipo', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final t in kTipos)
                  ChoiceChip(
                    avatar: Icon(tipoIcone(t), size: 18, color: tipoCor(t)),
                    label: Text(t),
                    selected: _tipo == t,
                    onSelected: (_) => setState(() => _tipo = t),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _escolherData,
              icon: const Icon(Icons.event),
              label: Text('${fmtData(_data)} (${relativo(_data)})'),
            ),
            if (turmas.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Turma (opcional)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Nenhuma'),
                    selected: _turma == null,
                    onSelected: (_) => setState(() => _turma = null),
                  ),
                  for (final t in turmas)
                    ChoiceChip(
                      label: Text(t.nome),
                      selected: _turma == t.nome,
                      onSelected: (_) => setState(() => _turma = t.nome),
                    ),
                ],
              ),
            ],
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_erro!, style: const TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.check),
                label: const Text('Salvar lembrete'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
