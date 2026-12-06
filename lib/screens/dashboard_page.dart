import 'package:flutter/material.dart';
import '../services/api_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<dynamic>> lancamentosFuture;

  static const Color amarelo = Color(0xFFFFD600);
  static const Color fundo = Color(0xFF080808);
  static const Color cardEscuro = Color(0xFF191919);

  @override
  void initState() {
    super.initState();
    carregarLancamentos();
  }

  void carregarLancamentos() {
    lancamentosFuture = ApiService.listarLancamentos();
  }

  Future<void> atualizar() async {
    setState(() {
      carregarLancamentos();
    });

    await lancamentosFuture;
  }

  double obterValor(dynamic lancamento) {
    final valor = lancamento['valor'];

    if (valor is num) {
      return valor.toDouble();
    }

    return double.tryParse(valor.toString()) ?? 0;
  }

  String formatarMoeda(double valor) {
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
          'FINANCE',
          style: TextStyle(
            color: amarelo,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            onPressed: atualizar,
            icon: const Icon(
              Icons.refresh,
              color: amarelo,
            ),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: lancamentosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: amarelo,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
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
                      'Não foi possível carregar seus dados.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: atualizar,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final lancamentos = snapshot.data ?? [];

          double receitas = 0;
          double despesas = 0;

          for (final item in lancamentos) {
            final valor = obterValor(item);
            final tipo = item['tipo'].toString().toUpperCase();

            if (tipo == 'RECEITA') {
              receitas += valor;
            } else if (tipo == 'DESPESA') {
              despesas += valor;
            }
          }

          final saldo = receitas - despesas;
          final recentes = lancamentos.take(5).toList();

          return RefreshIndicator(
            color: amarelo,
            backgroundColor: cardEscuro,
            onRefresh: atualizar,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Olá! Bem-vindo ao FINANCE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Confira o resumo das suas finanças.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),

                // SALDO ATUAL
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: cardEscuro,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: amarelo.withValues(alpha: 0.6),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            color: amarelo,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Saldo atual',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        formatarMoeda(saldo),
                        style: const TextStyle(
                          color: amarelo,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // RECEITAS E DESPESAS
                Row(
                  children: [
                    Expanded(
                      child: _cardResumo(
                        titulo: 'Receitas',
                        valor: receitas,
                        icone: Icons.trending_up,
                        cor: Colors.greenAccent,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _cardResumo(
                        titulo: 'Despesas',
                        valor: despesas,
                        icone: Icons.trending_down,
                        cor: Colors.redAccent,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                const Text(
                  'Últimos lançamentos',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                if (recentes.isEmpty)
                  const Card(
                    color: cardEscuro,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'Nenhum lançamento cadastrado.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),
                  ),

                ...recentes.map((item) {
                  final tipo = item['tipo'].toString().toUpperCase();
                  final receita = tipo == 'RECEITA';
                  final valor = obterValor(item);

                  return Card(
                    color: cardEscuro,
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: receita
                            ? Colors.green.withValues(alpha: 0.15)
                            : Colors.red.withValues(alpha: 0.15),
                        child: Icon(
                          receita
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: receita
                              ? Colors.greenAccent
                              : Colors.redAccent,
                        ),
                      ),
                      title: Text(
                        item['descricao']?.toString() ?? 'Sem descrição',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        item['categoria']?.toString() ?? 'Sem categoria',
                        style: const TextStyle(
                          color: Colors.white60,
                        ),
                      ),
                      trailing: Text(
                        '${receita ? '+' : '-'} ${formatarMoeda(valor)}',
                        style: TextStyle(
                          color: receita
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cardResumo({
    required String titulo,
    required double valor,
    required IconData icone,
    required Color cor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardEscuro,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icone,
            color: cor,
            size: 26,
          ),
          const SizedBox(height: 12),
          Text(
            titulo,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatarMoeda(valor),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }
}