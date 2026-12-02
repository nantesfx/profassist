import 'package:flutter/material.dart';
import '../models.dart';
import '../services/api_service.dart';
import '../state/app_state.dart';
import '../widgets.dart';

class EscolaScreen extends StatefulWidget {
  const EscolaScreen({super.key});

  @override
  State<EscolaScreen> createState() => _EscolaScreenState();
}

class _EscolaScreenState extends State<EscolaScreen> {
  final _nome = TextEditingController();
  final _cep = TextEditingController();
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _nome.dispose();
    _cep.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (_nome.text.trim().isEmpty) {
      setState(() => _erro = 'Informe o nome da escola.');
      return;
    }
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final e = await ApiService.buscarCep(_cep.text);
      AppState.instance.addEscola(Escola(
        nome: _nome.text.trim(),
        endereco: '${e['logradouro']}, ${e['bairro']}\n'
            '${e['localidade']}/${e['uf']} • CEP ${e['cep']}',
      ));
      _nome.clear();
      _cep.clear();
    } catch (ex) {
      _erro = ex.toString().replaceFirst('Exception: ', '');
    }
    if (mounted) setState(() => _carregando = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppState.instance;
    return Scaffold(
      appBar: gradientAppBar('Escolas'),
      body: ListenableBuilder(
        listenable: s,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              child: Column(
                children: [
                  TextField(
                    controller: _nome,
                    decoration: InputDecoration(
                      labelText: 'Nome da escola',
                      prefixIcon: const Icon(Icons.school),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _cep,
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _cadastrar(),
                    decoration: InputDecoration(
                      labelText: 'CEP',
                      prefixIcon: const Icon(Icons.location_on),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _carregando ? null : _cadastrar,
                      icon: _carregando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.add),
                      label: Text(_carregando ? 'Buscando...' : 'Cadastrar escola'),
                    ),
                  ),
                  if (_erro != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_erro!,
                          style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (s.escolas.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: EmptyState(
                    icone: Icons.school,
                    titulo: 'Nenhuma escola cadastrada',
                    subtitulo: 'Digite o nome e o CEP para buscar o endereço.'),
              )
            else
              for (final e in List<Escola>.from(s.escolas))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey('${e.nome}${e.endereco}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20)),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (_) => s.removeEscola(e),
                    child: AppCard(
                      child: Row(
                        children: [
                          const CircleAvatar(
                              backgroundColor: Colors.indigo,
                              foregroundColor: Colors.white,
                              child: Icon(Icons.school)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.nome,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                const SizedBox(height: 2),
                                Text(e.endereco,
                                    style:
                                        const TextStyle(color: Colors.black54)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
