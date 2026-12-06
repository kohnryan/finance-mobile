import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LancamentosScreen extends StatefulWidget {
  const LancamentosScreen({super.key});

  @override
  State<LancamentosScreen> createState() => _LancamentosScreenState();
}

class _LancamentosScreenState extends State<LancamentosScreen> {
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

  Future<void> abrirFormulario({
    Map<String, dynamic>? lancamento,
  }) async {
    final resultado = await showDialog<bool>(
      context: context,
      builder: (_) => CadastroLancamentoDialog(
        lancamento: lancamento,
      ),
    );

    if (resultado == true && mounted) {
      await atualizar();
    }
  }

  Future<void> excluirLancamento(
    Map<String, dynamic> lancamento,
  ) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir lançamento'),
        content: Text(
          'Deseja realmente excluir "${lancamento['descricao']}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await ApiService.excluirLancamento(
        lancamento['id'].toString(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lançamento excluído com sucesso!'),
        ),
      );

      await atualizar();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao excluir lançamento: $e'),
        ),
      );
    }
  }

  String formatarValor(dynamic valor) {
    final numero = valor is num
        ? valor.toDouble()
        : double.tryParse(valor.toString()) ?? 0;

    return 'R\$ ${numero.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        title: const Text(
          'Lançamentos',
          style: TextStyle(
            color: amarelo,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: atualizar,
            icon: const Icon(Icons.refresh, color: amarelo),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirFormulario(),
        backgroundColor: amarelo,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text(
          'Novo lançamento',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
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
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 50,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Não foi possível carregar os lançamentos.',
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

          final itens = snapshot.data ?? [];

          if (itens.isEmpty) {
            return RefreshIndicator(
              color: amarelo,
              backgroundColor: cardEscuro,
              onRefresh: atualizar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 130),
                  Icon(
                    Icons.receipt_long,
                    size: 70,
                    color: amarelo,
                  ),
                  SizedBox(height: 15),
                  Center(
                    child: Text(
                      'Nenhum lançamento cadastrado.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Clique em + para adicionar.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: amarelo,
            backgroundColor: cardEscuro,
            onRefresh: atualizar,
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              itemCount: itens.length,
              itemBuilder: (context, index) {
                final item = Map<String, dynamic>.from(itens[index]);
                final receita =
                    item['tipo'].toString().toUpperCase() == 'RECEITA';

                return Card(
                  color: cardEscuro,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: const BorderSide(color: Colors.white12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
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
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        '${item['categoria'] ?? 'Sem categoria'}\n'
                        '${item['data'] ?? ''}',
                        style: const TextStyle(
                          color: Colors.white60,
                        ),
                      ),
                    ),
                    isThreeLine: true,
                    trailing: SizedBox(
                      width: 125,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              '${receita ? '+' : '-'} ${formatarValor(item['valor'])}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: receita
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Editar',
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: amarelo,
                                  size: 20,
                                ),
                                onPressed: () {
                                  abrirFormulario(lancamento: item);
                                },
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Excluir',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                onPressed: () {
                                  excluirLancamento(item);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// FORMULÁRIO DE CADASTRO E EDIÇÃO

class CadastroLancamentoDialog extends StatefulWidget {
  final Map<String, dynamic>? lancamento;

  const CadastroLancamentoDialog({
    super.key,
    this.lancamento,
  });

  @override
  State<CadastroLancamentoDialog> createState() =>
      _CadastroLancamentoDialogState();
}

class _CadastroLancamentoDialogState
    extends State<CadastroLancamentoDialog> {
  static const Color amarelo = Color(0xFFFFD600);
  static const Color cardEscuro = Color(0xFF191919);

  final formKey = GlobalKey<FormState>();

  late final TextEditingController descricao;
  late final TextEditingController valor;
  late final TextEditingController data;

  String tipo = 'DESPESA';
  String categoria = 'Alimentação';

  bool salvando = false;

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

  bool get editando => widget.lancamento != null;

  @override
  void initState() {
    super.initState();

    final item = widget.lancamento;

    descricao = TextEditingController(
      text: item?['descricao']?.toString() ?? '',
    );

    valor = TextEditingController(
      text: item?['valor']?.toString() ?? '',
    );

    final dataSalva = item?['data']?.toString();

    data = TextEditingController(
      text: dataSalva != null && dataSalva.length >= 10
          ? dataSalva.substring(0, 10)
          : DateTime.now().toIso8601String().substring(0, 10),
    );

    if (item != null) {
      tipo = item['tipo']?.toString() ?? 'DESPESA';

      final categoriaSalva =
          item['categoria']?.toString() ?? 'Outros';

      categoria = categorias.contains(categoriaSalva)
          ? categoriaSalva
          : 'Outros';
    }
  }

  Future<void> salvar() async {
    if (!formKey.currentState!.validate()) return;

    setState(() => salvando = true);

    try {
      final valorNumerico = double.parse(
        valor.text.trim().replaceAll(',', '.'),
      );

      if (editando) {
        await ApiService.atualizarLancamento(
          id: widget.lancamento!['id'].toString(),
          descricao: descricao.text.trim(),
          valor: valorNumerico,
          tipo: tipo,
          categoria: categoria,
          data: data.text.trim(),
        );
      } else {
        await ApiService.criarLancamento(
          descricao: descricao.text.trim(),
          valor: valorNumerico,
          tipo: tipo,
          categoria: categoria,
          data: data.text.trim(),
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar lançamento: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => salvando = false);
      }
    }
  }

  @override
  void dispose() {
    descricao.dispose();
    valor.dispose();
    data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: cardEscuro,
      title: Text(
        editando ? 'Editar lançamento' : 'Novo lançamento',
        style: const TextStyle(
          color: amarelo,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SizedBox(
        width: 400,
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: tipo,
                  dropdownColor: cardEscuro,
                  decoration: const InputDecoration(
                    labelText: 'Tipo',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'DESPESA',
                      child: Text('Despesa'),
                    ),
                    DropdownMenuItem(
                      value: 'RECEITA',
                      child: Text('Receita'),
                    ),
                  ],
                  onChanged: salvando
                      ? null
                      : (v) {
                          if (v != null) {
                            setState(() => tipo = v);
                          }
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descricao,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Descrição',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Informe a descrição.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: valor,
                  style: const TextStyle(color: Colors.white),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Valor (R\$)',
                  ),
                  validator: (v) {
                    final numero = double.tryParse(
                      (v ?? '').trim().replaceAll(',', '.'),
                    );

                    if (numero == null || numero <= 0) {
                      return 'Informe um valor válido.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: categoria,
                  dropdownColor: cardEscuro,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                  ),
                  items: categorias.map((c) {
                    return DropdownMenuItem(
                      value: c,
                      child: Text(c),
                    );
                  }).toList(),
                  onChanged: salvando
                      ? null
                      : (v) {
                          if (v != null) {
                            setState(() => categoria = v);
                          }
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: data,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Data (AAAA-MM-DD)',
                    hintText: '2026-12-05',
                  ),
                  validator: (v) {
                    if (v == null ||
                        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)) {
                      return 'Informe a data no formato AAAA-MM-DD.';
                    }

                    final partes = v.split('-');
                    final ano = int.tryParse(partes[0]);
                    final mes = int.tryParse(partes[1]);
                    final dia = int.tryParse(partes[2]);

                    if (ano == null || mes == null || dia == null) {
                      return 'Informe uma data válida.';
                    }

                    final dataValidada = DateTime(ano, mes, dia);

                    if (dataValidada.year != ano ||
                        dataValidada.month != mes ||
                        dataValidada.day != dia) {
                      return 'Informe uma data válida.';
                    }

                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: salvando
              ? null
              : () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: salvando ? null : salvar,
          child: Text(
            salvando
                ? 'Salvando...'
                : editando
                    ? 'Salvar alterações'
                    : 'Cadastrar',
          ),
        ),
      ],
    );
  }
}