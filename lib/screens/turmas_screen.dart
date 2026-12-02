import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets.dart';
import 'turma_detalhe_screen.dart';

class TurmasScreen extends StatelessWidget {
  const TurmasScreen({super.key});

  Future<void> _nova(BuildContext context) async {
    final r = await formDialog(context,
        titulo: 'Nova turma',
        campos: ['Nome da turma (ex.: 7º A)', 'Disciplina (opcional)']);
    if (r != null) AppState.instance.addTurma(r[0], r[1]);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _nova(context),
            icon: const Icon(Icons.add),
            label: const Text('Nova turma'),
          ),
          body: Column(
            children: [
              PageHeader(
                  titulo: 'Turmas',
                  subtitulo: '${s.turmas.length} turmas • ${s.totalAlunos} alunos'),
              Expanded(
                child: s.turmas.isEmpty
                    ? const EmptyState(
                        icone: Icons.groups,
                        titulo: 'Nenhuma turma ainda',
                        subtitulo:
                            'Toque em "Nova turma" para cadastrar sua primeira turma e começar a fazer chamadas.')
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                        itemCount: s.turmas.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final t = s.turmas[i];
                          return AppCard(
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        TurmaDetalheScreen(turmaId: t.id))),
                            onLongPress: () async {
                              final ok = await confirmar(context, 'Excluir turma',
                                  'Excluir "${t.nome}" e todo o histórico de chamadas?');
                              if (ok) s.removeTurma(t.id);
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 52,
                                  height: 52,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      gradient: kGradient,
                                      borderRadius: BorderRadius.circular(16)),
                                  child: Text(
                                      t.nome.isEmpty
                                          ? '?'
                                          : t.nome[0].toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(t.nome,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold)),
                                      Text(
                                          t.disciplina.isEmpty
                                              ? 'Sem disciplina'
                                              : t.disciplina,
                                          style: const TextStyle(
                                              color: Colors.black54)),
                                      const SizedBox(height: 4),
                                      Text('${t.alunos.length} alunos',
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.indigo)),
                                    ],
                                  ),
                                ),
                                if (t.temChamada)
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(
                                        begin: 0, end: t.frequenciaMedia),
                                    duration: const Duration(milliseconds: 700),
                                    builder: (_, v, __) => SizedBox(
                                      width: 50,
                                      height: 50,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          SizedBox(
                                            width: 50,
                                            height: 50,
                                            child: CircularProgressIndicator(
                                              value: v,
                                              strokeWidth: 5,
                                              backgroundColor:
                                                  Colors.indigo.withAlpha(30),
                                            ),
                                          ),
                                          Text('${(v * 100).round()}%',
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  )
                                else
                                  const Icon(Icons.chevron_right),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
