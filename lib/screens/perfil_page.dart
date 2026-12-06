import 'package:flutter/material.dart';

import '../services/api_service.dart';

class PerfilPage extends StatelessWidget {
  final VoidCallback aoSair;

  const PerfilPage({
    super.key,
    required this.aoSair,
  });

  static const Color amarelo = Color(0xFFFFD600);
  static const Color fundo = Color(0xFF080808);
  static const Color cardEscuro = Color(0xFF191919);

  Future<void> confirmarSaida(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardEscuro,
        title: const Text(
          'Sair da conta?',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Deseja realmente encerrar sua sessão?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancelar',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: amarelo,
              foregroundColor: Colors.black,
            ),
            child: const Text('Sair'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      aoSair();
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ApiService.usuario ?? {};

    final nome = usuario['nome']?.toString() ?? 'Usuário';
    final email = usuario['email']?.toString() ?? 'E-mail não informado';
    final id = usuario['id']?.toString() ?? 'Não disponível';

    return Scaffold(
      backgroundColor: fundo,
      appBar: AppBar(
        backgroundColor: fundo,
        foregroundColor: Colors.white,
        title: const Text(
          'Meu Perfil',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: cardEscuro,
                shape: BoxShape.circle,
                border: Border.all(
                  color: amarelo,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.person,
                color: amarelo,
                size: 65,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              nome,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              email,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 35),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'INFORMAÇÕES DA CONTA',
                style: TextStyle(
                  color: amarelo,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: cardEscuro,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white12),
              ),
              child: Column(
                children: [
                  _informacao(
                    icone: Icons.person_outline,
                    titulo: 'Nome',
                    valor: nome,
                  ),
                  const Divider(color: Colors.white12, height: 28),
                  _informacao(
                    icone: Icons.email_outlined,
                    titulo: 'E-mail',
                    valor: email,
                  ),
                  const Divider(color: Colors.white12, height: 28),
                  _informacao(
                    icone: Icons.fingerprint,
                    titulo: 'ID da conta',
                    valor: id,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => confirmarSaida(context),
                icon: const Icon(Icons.logout),
                label: const Text(
                  'SAIR DA CONTA',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: amarelo,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _informacao({
    required IconData icone,
    required String titulo,
    required String valor,
  }) {
    return Row(
      children: [
        Icon(icone, color: amarelo, size: 25),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                valor,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}