import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils.dart';
import '../widgets.dart';

class FeriadosScreen extends StatefulWidget {
  const FeriadosScreen({super.key});

  @override
  State<FeriadosScreen> createState() => _FeriadosScreenState();
}

class _FeriadosScreenState extends State<FeriadosScreen> {
  int _ano = DateTime.now().year;
  late Future<List<Map<String, dynamic>>> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = ApiService.buscarFeriados(_ano);
  }

  void _mudarAno(int ano) {
    setState(() {
      _ano = ano;
      _futuro = ApiService.buscarFeriados(ano);
    });
  }

  @override
  Widget build(BuildContext context) {
    final anoAtual = DateTime.now().year;
    return Scaffold(
      appBar: gradientAppBar('Calendário letivo'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                for (final a in [anoAtual - 1, anoAtual, anoAtual + 1])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$a'),
                      selected: _ano == a,
                      onSelected: (_) => _mudarAno(a),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _futuro,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 40, color: Colors.grey),
                        const SizedBox(height: 8),
                        const Text('Não foi possível carregar os feriados.'),
                        TextButton(
                            onPressed: () => _mudarAno(_ano),
                            child: const Text('Tentar novamente')),
                      ],
                    ),
                  );
                }
                final lista = snap.data!;
                final hoje = DateTime.now();
                final hojeDia = DateTime(hoje.year, hoje.month, hoje.day);
                Map<String, dynamic>? proximo;
                for (final f in lista) {
                  if (!DateTime.parse(f['date']).isBefore(hojeDia)) {
                    proximo = f;
                    break;
                  }
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (proximo != null && _ano == anoAtual)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                            gradient: kGradient,
                            borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          children: [
                            const Icon(Icons.celebration,
                                color: Colors.white, size: 36),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Próximo feriado',
                                      style: TextStyle(color: Colors.white70)),
                                  Text(proximo['name'],
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                      '${relativo(DateTime.parse(proximo['date']))} • ${fmtData(DateTime.parse(proximo['date']))}',
                                      style: const TextStyle(
                                          color: Colors.white70)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    for (final f in lista)
                      Builder(builder: (_) {
                        final d = DateTime.parse(f['date']);
                        final passou = d.isBefore(hojeDia);
                        return Opacity(
                          opacity: passou ? 0.5 : 1,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AppCard(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 54,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                        color: Colors.indigo.withAlpha(25),
                                        borderRadius: BorderRadius.circular(14)),
                                    child: Column(
                                      children: [
                                        Text('${d.day}',
                                            style: const TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.indigo)),
                                        Text(mesAbrev(d.month),
                                            style: const TextStyle(
                                                fontSize: 11,
                                                color: Colors.indigo)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(f['name'],
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15)),
                                        Text(dataExtensa(d),
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black54)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
