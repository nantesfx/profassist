const _meses = [
  'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
  'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'
];
const _dias = [
  'Segunda-feira', 'Terça-feira', 'Quarta-feira', 'Quinta-feira',
  'Sexta-feira', 'Sábado', 'Domingo'
];

String _dois(int n) => n.toString().padLeft(2, '0');

String fmtData(DateTime d) => '${_dois(d.day)}/${_dois(d.month)}/${d.year}';
String isoData(DateTime d) => '${d.year}-${_dois(d.month)}-${_dois(d.day)}';
String dataExtensa(DateTime d) =>
    '${_dias[d.weekday - 1]}, ${d.day} de ${_meses[d.month - 1]}';
String mesAbrev(int m) => _meses[m - 1].substring(0, 3).toUpperCase();

int diasAte(DateTime d) {
  final h = DateTime.now();
  final a = DateTime(h.year, h.month, h.day);
  final b = DateTime(d.year, d.month, d.day);
  return b.difference(a).inDays;
}

String relativo(DateTime d) {
  final n = diasAte(d);
  if (n == 0) return 'Hoje';
  if (n == 1) return 'Amanhã';
  if (n == -1) return 'Ontem';
  if (n < 0) return 'Atrasado há ${-n} dias';
  return 'Em $n dias';
}

String saudacao() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Bom dia';
  if (h < 18) return 'Boa tarde';
  return 'Boa noite';
}
