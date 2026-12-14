import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/plano.dart';
import '../routes.dart';
import '../services/anuncios.dart';
import '../theme.dart';
import '../widgets/banner_anuncio.dart';
import '../widgets/limite_gratis.dart';
import 'gastos_screen.dart';
import 'inicio_screen.dart';
import 'ajustes_screen.dart';
import 'tarefas_screen.dart';

/// Tela "casca" com a barra de navegação inferior (Início | Gastos | Tarefas | Ajustes).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _aba = 0;
  bool _saiu = false;

  @override
  void initState() {
    super.initState();
    AppData.instance.addListener(_verificarCasa);
    Anuncios.instance.carregar();
  }

  @override
  void dispose() {
    AppData.instance.removeListener(_verificarCasa);
    super.dispose();
  }

  /// Saiu da casa ou foi removido (o sync avisa): volta para "Sua casa".
  void _verificarCasa() {
    final data = AppData.instance;
    if (_saiu || !mounted || !data.aberto || data.temCasa) return;
    _saiu = true;
    final aviso = data.avisoSaida;
    data.avisoSaida = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pushNamedAndRemoveUntil(context, Rotas.casa, (_) => false);
      if (aviso != null) messenger.showSnackBar(SnackBar(content: Text(aviso)));
    });
  }

  void _irPara(int aba) => setState(() => _aba = aba);

  Future<void> _novoGasto() async {
    final salvou = await Navigator.pushNamed(context, Rotas.novoGasto);
    if (!mounted || salvou != true) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gasto adicionado e dividido!')),
    );
  }

  /// Na versão grátis a casa tem até 3 tarefas abertas; no Premium, sem limite.
  Future<void> _novaTarefa() async {
    final pode = PlanoPremium.podeCriarTarefa(
        premium: Anuncios.instance.premium.value,
        abertas: AppData.instance.tarefas.length);
    if (!pode) return avisarLimiteDeTarefas(context);
    await Navigator.pushNamed(context, Rotas.novaTarefa);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _aba,
          children: [
            InicioScreen(
                onVerTodos: () => _irPara(1), onVerTarefas: () => _irPara(2)),
            const GastosScreen(),
            const TarefasScreen(),
            const AjustesScreen(),
          ],
        ),
      ),
      floatingActionButton: switch (_aba) {
        3 => null,
        2 => FloatingActionButton(
            onPressed: _novaTarefa,
            tooltip: 'Nova tarefa',
            child: const Icon(Icons.add_task, size: 28),
          ),
        _ => FloatingActionButton(
            onPressed: _novoGasto,
            tooltip: 'Novo gasto',
            child: const Icon(Icons.add, size: 30),
          ),
      },
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Banner da versão grátis só em Início e Gastos. Offstage mantém
          // o anúncio carregado ao trocar de aba (não recarrega toda vez).
          Offstage(offstage: _aba > 1, child: const BannerAnuncio()),
          _barra(),
        ],
      ),
    );
  }

  Widget _barra() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: NavigationBar(
        selectedIndex: _aba,
        onDestinationSelected: _irPara,
        destinations: [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long, color: AppColors.primary),
              label: 'Gastos'),
          NavigationDestination(
              icon: Icon(Icons.task_alt_outlined),
              selectedIcon: Icon(Icons.task_alt, color: AppColors.primary),
              label: 'Tarefas'),
          NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings, color: AppColors.primary),
              label: 'Ajustes'),
        ],
      ),
    );
  }
}
