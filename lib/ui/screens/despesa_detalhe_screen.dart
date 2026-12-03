import 'package:flutter/material.dart';

import '../../core/formatadores.dart';
import '../../data/models/despesa.dart';
import '../widgets/comprovante_imagem.dart';
import '../widgets/dialogos.dart';

// detalhe da despesa
class DespesaDetalheScreen extends StatelessWidget {
  const DespesaDetalheScreen({super.key, required this.despesa});

  final Despesa despesa;

  Future<void> _excluir(BuildContext context) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir despesa',
      mensagem: 'Excluir "${despesa.descricao}" (${formatarMoeda(despesa.valor)})?',
    );
    if (ok && context.mounted) Navigator.pop(context, 'excluir');
  }

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Despesa'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.pop(context, 'editar'),
          ),
          IconButton(
            tooltip: 'Excluir',
            icon: const Icon(Icons.delete),
            onPressed: () => _excluir(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          ComprovanteImagem(
            fotoLocal: despesa.fotoLocal,
            comprovanteUrl: despesa.comprovanteUrl,
            altura: 320,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(despesa.descricao, style: texto.headlineSmall),
                const SizedBox(height: 4),
                Text(formatarMoeda(despesa.valor), style: texto.headlineMedium),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.label, color: Color(despesa.categoriaCor ?? 0xFF9E9E9E)),
            title: const Text('Categoria'),
            subtitle: Text(despesa.categoriaNome ?? '-'),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Quem pagou'),
            subtitle: Text(despesa.participanteNome ?? '-'),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Data'),
            subtitle: Text(formatarData(despesa.data)),
          ),
        ],
      ),
    );
  }
}
