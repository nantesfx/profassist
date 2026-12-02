import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../utils.dart';
import '../widgets.dart';
import 'lembretes_screen.dart';
import 'recursos_screen.dart';
import 'turmas_screen.dart';

/// Estrutura principal com barra de navegação inferior.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _i = 0;

  Widget _pagina(int i) {
    switch (i) {
      case 0:
        return DashboardScreen(onNavigate: (n) => setState(() => _i = n));
      case 1:
        return const TurmasScreen();
      case 2:
        return const LembretesScreen();
      default:
        return const RecursosScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(key: ValueKey(_i), child: _pagina(_i)),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _i,
        onDestinationSelected: (n) => setState(() => _i = n),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups),
              label: 'Turmas'),
          NavigationDestination(
              icon: Icon(Icons.notifications_outlined),
              selectedIcon: Icon(Icons.notifications),
              label: 'Lembretes'),
          NavigationDestination(
              icon: Icon(Icons.apps_outlined),
              selectedIcon: Icon(Icons.apps),
              label: 'Recursos'),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  const DashboardScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final s = AppState.instance;
        final proximos = s.pendentes.take(3).toList();
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: EdgeInsets.fromLTRB(
                  20, MediaQuery.of(context).padding.top + 20, 20, 44),
              decoration: const BoxDecoration(
                gradient: kGradient,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${saudacao()}, professor(a)! 👋',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(dataExtensa(DateTime.now()),
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                        child: StatCard(
                            icone: Icons.groups,
                            valor: s.turmas.length,
                            rotulo: 'Turmas',
                            cor: Colors.indigo,
                            onTap: () => onNavigate(1))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatCard(
                            icone: Icons.person,
                            valor: s.totalAlunos,
                            rotulo: 'Alunos',
                            cor: Colors.teal,
                            onTap: () => onNavigate(1))),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatCard(
                            icone: Icons.notifications_active,
                            valor: s.pendentes.length,
                            rotulo: 'Pendentes',
                            cor: Colors.orange,
                            onTap: () => onNavigate(2))),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ações rápidas',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => onNavigate(1),
                          icon: const Icon(Icons.fact_check),
                          label: const Text('Fazer chamada'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () => abrirNovoLembrete(context),
                          icon: const Icon(Icons.add_alert),
                          label: const Text('Novo lembrete'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Próximos lembretes',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(
                          onPressed: () => onNavigate(2),
                          child: const Text('Ver todos')),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (proximos.isEmpty)
                    const AppCard(
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 12),
                          Expanded(
                              child: Text('Tudo em dia! Nenhum lembrete pendente.')),
                        ],
                      ),
                    )
                  else
                    for (final l in proximos)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppCard(
                          onTap: () => onNavigate(2),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                    color: tipoCor(l.tipo).withAlpha(30),
                                    borderRadius: BorderRadius.circular(14)),
                                child: Icon(tipoIcone(l.tipo),
                                    color: tipoCor(l.tipo)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.titulo,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    Text('${relativo(l.data)} • ${fmtData(l.data)}',
                                        style: TextStyle(
                                            color: diasAte(l.data) < 0
                                                ? Colors.red
                                                : Colors.black54,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
