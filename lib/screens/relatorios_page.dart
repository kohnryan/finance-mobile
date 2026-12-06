import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';

class RelatoriosPage extends StatefulWidget {
  const RelatoriosPage({super.key});

  @override
  State<RelatoriosPage> createState() => _RelatoriosPageState();
}

class _RelatoriosPageState extends State<RelatoriosPage> {
  static const Color amarelo = Color(0xFFFFD600);
  static const Color fundo = Color(0xFF080808);
  static const Color cardEscuro = Color(0xFF191919);

  late Future<List<dynamic>> lancamentosFuture;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  void carregarDados() {
    lancamentosFuture = ApiService.listarLancamentos();
  }

  Future<void> atualizar() async {
    setState(carregarDados);
    await lancamentosFuture;
  }

  double valorNumerico(dynamic valor) {
    if (valor is num) return valor.toDouble();
    return double.tryParse(valor.toString()) ?? 0;
  }

  String moeda(double valor) {
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        title: const Text(
          'Relatórios',
          style: TextStyle(
            color: amarelo,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: atualizar,
            icon: const Icon(Icons.refresh, color: amarelo),
            tooltip: 'Atualizar relatórios',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: lancamentosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: amarelo),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Erro ao carregar os relatórios.',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: atualizar,
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          final itens = snapshot.data ?? [];

          double receitas = 0;
          double despesas = 0;

          final Map<String, double> categorias = {};

          for (final registro in itens) {
            final item = Map<String, dynamic>.from(registro);
            final valor = valorNumerico(item['valor']);
            final tipo = item['tipo']?.toString();
            final categoria = item['categoria']?.toString() ?? 'Outros';

            if (tipo == 'RECEITA') {
              receitas += valor;
            } else if (tipo == 'DESPESA') {
              despesas += valor;
              categorias[categoria] =
                  (categorias[categoria] ?? 0) + valor;
            }
          }

          final saldo = receitas - despesas;

          final cores = [
            amarelo,
            Colors.orange,
            Colors.blueAccent,
            Colors.purpleAccent,
            Colors.tealAccent,
            Colors.pinkAccent,
            Colors.indigoAccent,
            Colors.cyanAccent,
          ];

          final categoriasOrdenadas = categorias.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return RefreshIndicator(
            color: amarelo,
            backgroundColor: cardEscuro,
            onRefresh: atualizar,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Visão geral',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: amarelo,
                  ),
                ),
                const SizedBox(height: 14),

                _cardResumo(
                  'Receitas',
                  receitas,
                  Colors.greenAccent,
                  Icons.trending_up,
                ),
                const SizedBox(height: 10),

                _cardResumo(
                  'Despesas',
                  despesas,
                  Colors.redAccent,
                  Icons.trending_down,
                ),
                const SizedBox(height: 10),

                _cardResumo(
                  'Saldo',
                  saldo,
                  saldo >= 0 ? amarelo : Colors.redAccent,
                  Icons.account_balance_wallet_outlined,
                ),

                const SizedBox(height: 28),

                const Text(
                  'Receitas x Despesas',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                Card(
                  color: cardEscuro,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: [
                            receitas,
                            despesas,
                            1.0,
                          ].reduce((a, b) => a > b ? a : b) * 1.25,
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            getDrawingHorizontalLine: (value) {
                              return const FlLine(
                                color: Colors.white12,
                                strokeWidth: 1,
                              );
                            },
                          ),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final titulo = value.toInt() == 0
                                      ? 'Receitas'
                                      : 'Despesas';

                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      titulo,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: [
                            _grupoBarra(
                              0,
                              receitas,
                              Colors.greenAccent,
                            ),
                            _grupoBarra(
                              1,
                              despesas,
                              Colors.redAccent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Despesas por categoria',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                if (categoriasOrdenadas.isEmpty)
                  const Card(
                    color: cardEscuro,
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'Nenhuma despesa cadastrada.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                  )
                else
                  Card(
                    color: cardEscuro,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          SizedBox(
                            height: 210,
                            child: PieChart(
                              PieChartData(
                                centerSpaceRadius: 45,
                                sectionsSpace: 3,
                                sections: List.generate(
                                  categoriasOrdenadas.length,
                                  (index) {
                                    final entrada =
                                        categoriasOrdenadas[index];

                                    final percentual = despesas > 0
                                        ? entrada.value / despesas * 100
                                        : 0.0;

                                    return PieChartSectionData(
                                      color: cores[index % cores.length],
                                      value: entrada.value,
                                      title:
                                          '${percentual.toStringAsFixed(0)}%',
                                      radius: 65,
                                      titleStyle: const TextStyle(
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          ...List.generate(
                            categoriasOrdenadas.length,
                            (index) {
                              final entrada = categoriasOrdenadas[index];

                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 13,
                                      height: 13,
                                      decoration: BoxDecoration(
                                        color: cores[index % cores.length],
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        entrada.key,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      moeda(entrada.value),
                                      style: const TextStyle(
                                        color: amarelo,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 28),

                Card(
                  color: cardEscuro,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resumo dos lançamentos',
                          style: TextStyle(
                            color: amarelo,
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _linhaResumo(
                          'Total de lançamentos',
                          '${itens.length}',
                        ),
                        _linhaResumo(
                          'Quantidade de receitas',
                          '${itens.where((e) => e['tipo'] == 'RECEITA').length}',
                        ),
                        _linhaResumo(
                          'Quantidade de despesas',
                          '${itens.where((e) => e['tipo'] == 'DESPESA').length}',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  BarChartGroupData _grupoBarra(
    int x,
    double valor,
    Color cor,
  ) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: valor,
          color: cor,
          width: 42,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  Widget _cardResumo(
    String titulo,
    double valor,
    Color cor,
    IconData icone,
  ) {
    return Card(
      color: cardEscuro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Colors.white12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: cor.withValues(alpha: 0.12),
              child: Icon(icone, color: cor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    moeda(valor),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: cor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _linhaResumo(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            valor,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}