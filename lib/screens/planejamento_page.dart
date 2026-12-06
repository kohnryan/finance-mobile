import 'package:flutter/material.dart';

import '../services/api_service.dart';

class PlanejamentoPage extends StatefulWidget {
  const PlanejamentoPage({super.key});

  @override
  State<PlanejamentoPage> createState() => _PlanejamentoPageState();
}

class _PlanejamentoPageState extends State<PlanejamentoPage> {
  static const Color amarelo = Color(0xFFFFD600);
  static const Color fundo = Color(0xFF080808);
  static const Color cardEscuro = Color(0xFF191919);

  final List<String> categorias = [
    'Alimentação',
    'Transporte',
    'Moradia',
    'Educação',
    'Lazer',
    'Saúde',
    'Salário',
    'Outros',
  ];

  final List<String> meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];

  late Future<List<dynamic>> dadosFuture;

  int mesSelecionado = DateTime.now().month;
  int anoSelecionado = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    dadosFuture = _buscarDados();
  }

  Future<List<dynamic>> _buscarDados() async {
    final resultados = await Future.wait([
      ApiService.listarPlanejamentosPorMes(
        mes: mesSelecionado,
        ano: anoSelecionado,
      ),
      ApiService.listarLancamentos(),
    ]);

    return resultados;
  }

  void carregarDados() {
    if (!mounted) return;

    setState(() {
      dadosFuture = _buscarDados();
    });
  }

  double converterValor(dynamic valor) {
    return double.tryParse(valor.toString()) ?? 0;
  }

  double calcularGasto(
    List<dynamic> lancamentos,
    String categoria,
  ) {
    double total = 0;

    for (final item in lancamentos) {
      if (item['tipo'] != 'DESPESA') continue;
      if (item['categoria'] != categoria) continue;

      final dataTexto = item['data']?.toString() ?? '';

      if (dataTexto.length < 10) continue;

      final data = DateTime.tryParse(dataTexto.substring(0, 10));

      if (data == null) continue;

      if (data.month == mesSelecionado &&
          data.year == anoSelecionado) {
        total += converterValor(item['valor']);
      }
    }

    return total;
  }

  String formatarMoeda(double valor) {
    return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  InputDecoration decoracaoCampo(String titulo) {
    return InputDecoration(
      labelText: titulo,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: fundo,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 18,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: amarelo,
          width: 2,
        ),
      ),
    );
  }

  Future<void> abrirFormulario({
    Map<String, dynamic>? planejamento,
  }) async {
    final editando = planejamento != null;

    final categoriaExistente =
        planejamento?['categoria']?.toString();

    String categoriaSelecionada =
        categorias.contains(categoriaExistente)
            ? categoriaExistente!
            : categorias.first;

    // O formulário usa initialValue e onSaved.
    // Assim não existe TextEditingController para ser descartado
    // enquanto o diálogo ainda está sendo reconstruído.
    final formKey = GlobalKey<FormState>();

    String limiteTexto =
        planejamento?['limiteMensal']?.toString() ?? '';

    final resultado = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            return AlertDialog(
              backgroundColor: cardEscuro,
              title: Text(
                editando
                    ? 'Editar planejamento'
                    : 'Novo planejamento',
                style: const TextStyle(
                  color: amarelo,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: categoriaSelecionada,
                        isExpanded: true,
                        dropdownColor: cardEscuro,
                        style: const TextStyle(color: Colors.white),
                        decoration: decoracaoCampo('Categoria'),
                        items: categorias.map((categoria) {
                          return DropdownMenuItem<String>(
                            value: categoria,
                            child: Text(categoria),
                          );
                        }).toList(),
                        onChanged: (valor) {
                          if (valor != null) {
                            atualizarDialog(() {
                              categoriaSelecionada = valor;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        initialValue: limiteTexto,
                        style: const TextStyle(color: Colors.white),
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: decoracaoCampo(
                          'Limite mensal (R\$)',
                        ),
                        onSaved: (valor) {
                          limiteTexto = valor ?? '';
                        },
                        validator: (valor) {
                          final numero = double.tryParse(
                            (valor ?? '')
                                .trim()
                                .replaceAll(',', '.'),
                          );

                          if (numero == null || numero <= 0) {
                            return 'Informe um limite válido.';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${meses[mesSelecionado - 1]} de $anoSelecionado',
                        style: const TextStyle(
                          color: amarelo,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: amarelo,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    formKey.currentState!.save();

                    final limite = double.parse(
                      limiteTexto.trim().replaceAll(',', '.'),
                    );

                    Navigator.pop(
                      dialogContext,
                      {
                        'categoria': categoriaSelecionada,
                        'limiteMensal': limite,
                      },
                    );
                  },
                  child: Text(
                    editando ? 'Salvar' : 'Cadastrar',
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (resultado == null) return;

    try {
      if (editando) {
        await ApiService.atualizarPlanejamento(
          id: planejamento['id'].toString(),
          categoria: resultado['categoria'],
          limiteMensal: resultado['limiteMensal'],
          mes: mesSelecionado,
          ano: anoSelecionado,
        );
      } else {
        await ApiService.criarPlanejamento(
          categoria: resultado['categoria'],
          limiteMensal: resultado['limiteMensal'],
          mes: mesSelecionado,
          ano: anoSelecionado,
        );
      }

      if (!mounted) return;

      carregarDados();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: cardEscuro,
          content: Text(
            editando
                ? 'Planejamento atualizado!'
                : 'Planejamento cadastrado!',
            style: const TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> excluirPlanejamento(
    Map<String, dynamic> planejamento,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardEscuro,
          title: const Text(
            'Excluir planejamento',
            style: TextStyle(color: amarelo),
          ),
          content: Text(
            'Deseja realmente excluir o limite de '
            '${planejamento['categoria']}?',
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      await ApiService.excluirPlanejamento(
        planejamento['id'].toString(),
      );

      if (!mounted) return;

      carregarDados();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: cardEscuro,
          content: Text(
            'Planejamento excluído!',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao excluir: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  IconData iconeCategoria(String categoria) {
    switch (categoria) {
      case 'Alimentação':
        return Icons.restaurant;
      case 'Transporte':
        return Icons.directions_bus;
      case 'Moradia':
        return Icons.home;
      case 'Educação':
        return Icons.school;
      case 'Lazer':
        return Icons.sports_esports;
      case 'Saúde':
        return Icons.health_and_safety;
      case 'Salário':
        return Icons.payments;
      default:
        return Icons.category;
    }
  }

  Widget construirCard(
    Map<String, dynamic> planejamento,
    List<dynamic> lancamentos,
  ) {
    final categoria = planejamento['categoria'].toString();

    final limite = converterValor(
      planejamento['limiteMensal'],
    );

    final gasto = calcularGasto(
      lancamentos,
      categoria,
    );

    final restante = limite - gasto;

    final percentual = limite > 0 ? gasto / limite : 0.0;

    final progresso = percentual.clamp(0.0, 1.0).toDouble();

    final cor = percentual >= 1
        ? Colors.redAccent
        : percentual >= 0.8
            ? Colors.orange
            : amarelo;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      color: cardEscuro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: amarelo.withValues(alpha: 0.15),
                  child: Icon(
                    iconeCategoria(categoria),
                    color: amarelo,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    categoria,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Editar',
                  onPressed: () {
                    abrirFormulario(
                      planejamento: planejamento,
                    );
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: amarelo,
                  ),
                ),
                IconButton(
                  tooltip: 'Excluir',
                  onPressed: () {
                    excluirPlanejamento(planejamento);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Gasto',
                  style: TextStyle(color: Colors.white70),
                ),
                Text(
                  formatarMoeda(gasto),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progresso,
                minHeight: 10,
                backgroundColor: Colors.white24,
                valueColor: AlwaysStoppedAnimation<Color>(cor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Limite: ${formatarMoeda(limite)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                Text(
                  '${(percentual * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: cor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              restante >= 0
                  ? 'Disponível: ${formatarMoeda(restante)}'
                  : 'Excedido em: ${formatarMoeda(restante.abs())}',
              style: TextStyle(
                color: restante >= 0 ? amarelo : Colors.redAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget construirSeletores() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
      decoration: const BoxDecoration(
        color: cardEscuro,
        border: Border(
          bottom: BorderSide(color: Colors.white12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Acompanhe seus limites de gastos',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: mesSelecionado,
                  isExpanded: true,
                  dropdownColor: cardEscuro,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracaoCampo('Mês'),
                  items: List.generate(12, (index) {
                    return DropdownMenuItem<int>(
                      value: index + 1,
                      child: Text(
                        meses[index],
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
                  onChanged: (valor) {
                    if (valor == null) return;

                    setState(() {
                      mesSelecionado = valor;
                      dadosFuture = _buscarDados();
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: anoSelecionado,
                  isExpanded: true,
                  dropdownColor: cardEscuro,
                  style: const TextStyle(color: Colors.white),
                  decoration: decoracaoCampo('Ano'),
                  items: List.generate(7, (index) {
                    final ano = DateTime.now().year - 2 + index;

                    return DropdownMenuItem<int>(
                      value: ano,
                      child: Text(ano.toString()),
                    );
                  }),
                  onChanged: (valor) {
                    if (valor == null) return;

                    setState(() {
                      anoSelecionado = valor;
                      dadosFuture = _buscarDados();
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget construirResumo(
    double totalLimites,
    double totalGastos,
  ) {
    return Card(
      elevation: 2,
      color: cardEscuro,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Resumo do mês',
              style: TextStyle(
                color: amarelo,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text(
                      'Limites',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatarMoeda(totalLimites),
                      style: const TextStyle(
                        color: amarelo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Column(
                  children: [
                    const Text(
                      'Gastos',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      formatarMoeda(totalGastos),
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        title: const Text(
          'Planejamento financeiro',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: amarelo),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirFormulario(),
        backgroundColor: amarelo,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text(
          'Novo limite',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          construirSeletores(),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: dadosFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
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
                            color: Colors.redAccent,
                            size: 45,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Não foi possível carregar os planejamentos.\n'
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: carregarDados,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final planejamentos =
                    snapshot.data![0] as List<dynamic>;

                final lancamentos =
                    snapshot.data![1] as List<dynamic>;

                if (planejamentos.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_outlined,
                            size: 65,
                            color: amarelo,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Nenhum planejamento cadastrado.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Cadastre um limite mensal para começar '
                            'a acompanhar seus gastos.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                double totalLimites = 0;
                double totalGastos = 0;

                for (final item in planejamentos) {
                  final categoria = item['categoria'].toString();

                  totalLimites += converterValor(
                    item['limiteMensal'],
                  );

                  totalGastos += calcularGasto(
                    lancamentos,
                    categoria,
                  );
                }

                return RefreshIndicator(
                  color: amarelo,
                  backgroundColor: cardEscuro,
                  onRefresh: () async {
                    carregarDados();
                    await dadosFuture;
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      16,
                      16,
                      100,
                    ),
                    children: [
                      construirResumo(
                        totalLimites,
                        totalGastos,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Limites por categoria',
                        style: TextStyle(
                          color: amarelo,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...planejamentos.map((item) {
                        return construirCard(
                          Map<String, dynamic>.from(item),
                          lancamentos,
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}