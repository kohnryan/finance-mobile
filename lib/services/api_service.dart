import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://finance-api-1p0z.onrender.com/api';

  static String? token;
  static Map<String, dynamic>? usuario;

  // CABEÃ‡ALHOS DE AUTENTICAÃ‡ÃƒO
  static Map<String, String> get headers => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json; charset=utf-8',
      };

  // ENCERRAR SESSÃƒO
  static void encerrarSessao() {
    token = null;
    usuario = null;
  }

  // ==============================
  // CADASTRO DE USUÃRIO
  // ==============================

  static Future<Map<String, dynamic>> criarUsuario({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios'),
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'nome': nome,
        'email': email,
        'senha': senha,
      }),
    );

    final resultado = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(resultado);
    }

    throw Exception(
      resultado['erro'] ?? 'NÃ£o foi possÃ­vel criar a conta.',
    );
  }

  // ==============================
  // LOGIN
  // ==============================

  static Future<Map<String, dynamic>> login(
    String email,
    String senha,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json; charset=utf-8',
      },
      body: jsonEncode({
        'email': email,
        'senha': senha,
      }),
    );

    final resultado = jsonDecode(response.body);

    if (response.statusCode == 200) {
      token = resultado['token'];

      usuario = resultado['usuario'] != null
          ? Map<String, dynamic>.from(resultado['usuario'])
          : null;

      return Map<String, dynamic>.from(resultado);
    }

    throw Exception(
      resultado['erro'] ?? 'Falha no login.',
    );
  }

  // ==============================
  // DADOS DO USUÃRIO AUTENTICADO
  // ==============================

  static Future<Map<String, dynamic>> buscarUsuarioAutenticado() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final resultado = Map<String, dynamic>.from(
        jsonDecode(response.body),
      );

      usuario = {
        ...?usuario,
        ...resultado,
      };

      return usuario!;
    }

    throw Exception(
      'Erro ao buscar usuÃ¡rio: ${response.statusCode}',
    );
  }

  // ==============================
  // LANÃ‡AMENTOS
  // ==============================

  // LISTAR LANÃ‡AMENTOS
  static Future<List<dynamic>> listarLancamentos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/lancamentos'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      'Erro ao buscar lanÃ§amentos: ${response.statusCode}',
    );
  }

  // CRIAR LANÃ‡AMENTO
  static Future<Map<String, dynamic>> criarLancamento({
    required String descricao,
    required double valor,
    required String tipo,
    required String categoria,
    required String data,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/lancamentos'),
      headers: headers,
      body: jsonEncode({
        'descricao': descricao,
        'valor': valor,
        'tipo': tipo,
        'categoria': categoria,
        'data': data,
      }),
    );

    final resultado = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(resultado);
    }

    throw Exception(
      resultado['erro'] ?? 'Erro ao criar lanÃ§amento.',
    );
  }

  // EDITAR LANÃ‡AMENTO
  static Future<Map<String, dynamic>> atualizarLancamento({
    required String id,
    required String descricao,
    required double valor,
    required String tipo,
    required String categoria,
    required String data,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/lancamentos/$id'),
      headers: headers,
      body: jsonEncode({
        'descricao': descricao,
        'valor': valor,
        'tipo': tipo,
        'categoria': categoria,
        'data': data,
      }),
    );

    final resultado = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(resultado);
    }

    throw Exception(
      resultado['erro'] ?? 'Erro ao atualizar lanÃ§amento.',
    );
  }

  // EXCLUIR LANÃ‡AMENTO
  static Future<void> excluirLancamento(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/lancamentos/$id'),
      headers: headers,
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Erro ao excluir lanÃ§amento: ${response.statusCode}',
      );
    }
  }

  // ==============================
  // PLANEJAMENTOS
  // ==============================

  // LISTAR PLANEJAMENTOS
  static Future<List<dynamic>> listarPlanejamentos() async {
    final response = await http.get(
      Uri.parse('$baseUrl/planejamentos'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      'Erro ao buscar planejamentos: ${response.statusCode}',
    );
  }

  // LISTAR PLANEJAMENTOS POR MÃŠS
  static Future<List<dynamic>> listarPlanejamentosPorMes({
    required int mes,
    required int ano,
  }) async {
    final uri = Uri.parse('$baseUrl/planejamentos/mes').replace(
      queryParameters: {
        'mes': mes.toString(),
        'ano': ano.toString(),
      },
    );

    final response = await http.get(
      uri,
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }

    throw Exception(
      'Erro ao buscar planejamentos do mÃªs: ${response.statusCode}',
    );
  }

  // CRIAR PLANEJAMENTO
  static Future<Map<String, dynamic>> criarPlanejamento({
    required String categoria,
    required double limiteMensal,
    required int mes,
    required int ano,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/planejamentos'),
      headers: headers,
      body: jsonEncode({
        'categoria': categoria,
        'limiteMensal': limiteMensal,
        'mes': mes,
        'ano': ano,
      }),
    );

    final resultado = jsonDecode(response.body);

    if (response.statusCode == 201) {
      return Map<String, dynamic>.from(resultado);
    }

    throw Exception(
      resultado['erro'] ?? 'Erro ao criar planejamento.',
    );
  }

  // EDITAR PLANEJAMENTO
  static Future<Map<String, dynamic>> atualizarPlanejamento({
    required String id,
    required String categoria,
    required double limiteMensal,
    required int mes,
    required int ano,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/planejamentos/$id'),
      headers: headers,
      body: jsonEncode({
        'categoria': categoria,
        'limiteMensal': limiteMensal,
        'mes': mes,
        'ano': ano,
      }),
    );

    final resultado = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(resultado);
    }

    throw Exception(
      resultado['erro'] ?? 'Erro ao atualizar planejamento.',
    );
  }

  // EXCLUIR PLANEJAMENTO
  static Future<void> excluirPlanejamento(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/planejamentos/$id'),
      headers: headers,
    );

    if (response.statusCode != 204) {
      throw Exception(
        'Erro ao excluir planejamento: ${response.statusCode}',
      );
    }
  }
}
