import 'package:flutter/material.dart';
import '../models.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets.dart';

class LivrosScreen extends StatefulWidget {
  const LivrosScreen({super.key});

  @override
  State<LivrosScreen> createState() => _LivrosScreenState();
}

class _LivrosScreenState extends State<LivrosScreen> {
  final _busca = TextEditingController();
  List<Leitura> _resultados = [];
  bool _carregando = false;
  bool _buscou = false;
  bool _verSalvos = false;
  String? _erro;

  static const _sugestoes = [
    'Educação', 'Matemática', 'História', 'Ciências', 'Português', 'Geografia'
  ];

  @override
  void dispose() {
    _busca.dispose();
    super.dispose();
  }

  Future<void> _buscar() async {
    final termo = _busca.text.trim();
    if (termo.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _carregando = true;
      _erro = null;
      _verSalvos = false;
    });
    try {
      final r = await ApiService.buscarLivros(termo);
      _resultados = r
          .map((l) => Leitura(
                titulo: (l['title'] ?? 'Sem título') as String,
                autores: (l['author_name'] as List?)?.join(', ') ??
                    'Autor desconhecido',
                ano: l['first_publish_year']?.toString() ?? '',
              ))
          .toList();
      _buscou = true;
    } catch (_) {
      _erro = 'Não foi possível buscar. Verifique sua conexão.';
    }
    if (mounted) setState(() => _carregando = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      appBar: gradientAppBar('Sugestões de leitura'),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) {
          final lista = _verSalvos ? s.leituras : _resultados;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _busca,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _buscar(),
                  decoration: InputDecoration(
                    labelText: 'Busque um tema ou disciplina',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                        icon: const Icon(Icons.arrow_forward),
                        onPressed: _buscar),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final t in _sugestoes)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(t),
                          onPressed: () {
                            _busca.text = t;
                            _buscar();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Resultados'),
                      selected: !_verSalvos,
                      onSelected: (_) => setState(() => _verSalvos = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      avatar: const Icon(Icons.bookmark, size: 18),
                      label: Text('Meus materiais (${s.leituras.length})'),
                      selected: _verSalvos,
                      onSelected: (_) => setState(() => _verSalvos = true),
                    ),
                  ],
                ),
              ),
              if (_carregando) const LinearProgressIndicator(),
              if (_erro != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_erro!, style: const TextStyle(color: Colors.red)),
                ),
              Expanded(
                child: lista.isEmpty
                    ? EmptyState(
                        icone: _verSalvos ? Icons.bookmark_border : Icons.menu_book,
                        titulo: _verSalvos
                            ? 'Nenhum material salvo'
                            : (_buscou
                                ? 'Nada encontrado'
                                : 'Descubra novas leituras'),
                        subtitulo: _verSalvos
                            ? 'Toque no marcador de um livro para guardá-lo aqui.'
                            : (_buscou
                                ? 'Tente outro termo, de preferência em inglês.'
                                : 'Toque em um tema acima ou digite o que procura.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: lista.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final l = lista[i];
                          final salvo = s.leituraSalva(l.titulo);
                          return AppCard(
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 58,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      color: kPaleta[
                                          l.titulo.hashCode.abs() % kPaleta.length],
                                      borderRadius: BorderRadius.circular(8)),
                                  child: Text(
                                      l.titulo.isEmpty
                                          ? '?'
                                          : l.titulo[0].toUpperCase(),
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
                                      Text(l.titulo,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold)),
                                      Text(l.autores,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              color: Colors.black54)),
                                      if (l.ano.isNotEmpty)
                                        Text('Publicado em ${l.ano}',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.indigo)),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: salvo ? 'Remover' : 'Salvar',
                                  onPressed: () => s.alternarLeitura(l),
                                  icon: Icon(
                                      salvo
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: Colors.indigo),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
