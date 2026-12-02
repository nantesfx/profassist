import 'package:flutter/material.dart';

const kGradient = LinearGradient(
  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const kTipos = ['Prova', 'Entrega', 'Planejamento', 'Reunião', 'Outro'];

IconData tipoIcone(String t) {
  switch (t) {
    case 'Prova':
      return Icons.quiz;
    case 'Entrega':
      return Icons.assignment;
    case 'Planejamento':
      return Icons.event_note;
    case 'Reunião':
      return Icons.groups;
    default:
      return Icons.push_pin;
  }
}

Color tipoCor(String t) {
  switch (t) {
    case 'Prova':
      return Colors.red;
    case 'Entrega':
      return Colors.orange;
    case 'Planejamento':
      return Colors.purple;
    case 'Reunião':
      return Colors.blue;
    default:
      return Colors.teal;
  }
}

const kPaleta = [
  Color(0xFF4F46E5), Color(0xFF0EA5E9), Color(0xFF10B981),
  Color(0xFFF59E0B), Color(0xFFEF4444), Color(0xFF8B5CF6),
];

PreferredSizeWidget gradientAppBar(String titulo,
    {List<Widget>? actions, PreferredSizeWidget? bottom}) {
  return AppBar(
    title: Text(titulo),
    foregroundColor: Colors.white,
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    actions: actions,
    bottom: bottom,
    flexibleSpace: Container(decoration: const BoxDecoration(gradient: kGradient)),
  );
}

class PageHeader extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  const PageHeader({super.key, required this.titulo, required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 16, 20, 24),
      decoration: const BoxDecoration(
        gradient: kGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style: const TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(subtitulo, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsets padding;
  final Color? color;
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: color ?? Colors.white,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.indigo.withAlpha(20)),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icone;
  final String titulo;
  final String subtitulo;
  const EmptyState(
      {super.key,
      required this.icone,
      required this.titulo,
      required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: Colors.indigo.withAlpha(25), shape: BoxShape.circle),
              child: Icon(icone, size: 40, color: Colors.indigo),
            ),
            const SizedBox(height: 16),
            Text(titulo,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(subtitulo,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icone;
  final int valor;
  final String rotulo;
  final Color cor;
  final VoidCallback? onTap;
  const StatCard(
      {super.key,
      required this.icone,
      required this.valor,
      required this.rotulo,
      required this.cor,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, color: cor),
          const SizedBox(height: 6),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: valor),
            duration: const Duration(milliseconds: 600),
            builder: (_, v, __) => Text('$v',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ),
          Text(rotulo,
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ],
      ),
    );
  }
}

Future<bool> confirmar(BuildContext context, String titulo, String msg) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(titulo),
      content: Text(msg),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir')),
      ],
    ),
  );
  return r ?? false;
}

/// Diálogo com campos de texto. Retorna os textos ou null se cancelado.
/// O primeiro campo é obrigatório.
Future<List<String>?> formDialog(BuildContext context,
    {required String titulo, required List<String> campos}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _FormDialog(titulo: titulo, campos: campos),
  );
}

class _FormDialog extends StatefulWidget {
  final String titulo;
  final List<String> campos;
  const _FormDialog({required this.titulo, required this.campos});

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  late final List<TextEditingController> _c =
      widget.campos.map((_) => TextEditingController()).toList();
  String? _erro;

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    super.dispose();
  }

  void _ok() {
    if (_c.first.text.trim().isEmpty) {
      setState(() => _erro = 'Preencha o primeiro campo.');
      return;
    }
    Navigator.pop(context, _c.map((e) => e.text.trim()).toList());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(widget.titulo),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _c.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextField(
                  controller: _c[i],
                  autofocus: i == 0,
                  decoration: InputDecoration(
                    labelText: widget.campos[i],
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_erro!, style: const TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar')),
        FilledButton(onPressed: _ok, child: const Text('Salvar')),
      ],
    );
  }
}
