import 'package:flutter/material.dart';
import '../widgets.dart';
import 'escola_screen.dart';
import 'feriados_screen.dart';
import 'livros_screen.dart';

class RecursosScreen extends StatelessWidget {
  const RecursosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final itens = [
      _Recurso('Escolas', 'Cadastre escolas e busque o endereço pelo CEP',
          'API: ViaCEP', Icons.school, const EscolaScreen()),
      _Recurso('Calendário letivo', 'Feriados nacionais para planejar suas aulas',
          'API: BrasilAPI', Icons.calendar_month, const FeriadosScreen()),
      _Recurso('Sugestões de leitura', 'Encontre livros por tema ou disciplina',
          'API: Open Library', Icons.menu_book, const LivrosScreen()),
    ];
    return Column(
      children: [
        const PageHeader(
            titulo: 'Recursos', subtitulo: 'Ferramentas de apoio ao professor'),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: AppCard(
            child: Row(
              children: [
                Icon(Icons.lock, color: Colors.green),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                      'Seus dados ficam salvos só neste aparelho. Sem login, sem cadastro e sem enviar nada para a escola.',
                      style: TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: itens.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final r = itens[i];
              return AppCard(
                onTap: () => Navigator.push(
                    context, MaterialPageRoute(builder: (_) => r.tela)),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                          gradient: kGradient,
                          borderRadius: BorderRadius.circular(18)),
                      child: Icon(r.icone, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.titulo,
                              style: const TextStyle(
                                  fontSize: 17, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 2),
                          Text(r.descricao,
                              style: const TextStyle(color: Colors.black54)),
                          const SizedBox(height: 4),
                          Text(r.api,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.indigo)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Recurso {
  final String titulo, descricao, api;
  final IconData icone;
  final Widget tela;
  _Recurso(this.titulo, this.descricao, this.api, this.icone, this.tela);
}
