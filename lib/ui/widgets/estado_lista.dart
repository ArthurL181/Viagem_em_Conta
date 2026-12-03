import 'package:flutter/material.dart';

import '../../cubits/crud_state.dart';

// mostra a lista conforme o estado
class EstadoLista<T> extends StatelessWidget {
  const EstadoLista({
    super.key,
    required this.state,
    required this.itemBuilder,
    required this.mensagemVazia,
    this.iconeVazio = Icons.inbox_outlined,
    this.aoTentarNovamente,
  });

  final CrudState<T> state;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String mensagemVazia;
  final IconData iconeVazio;
  final VoidCallback? aoTentarNovamente;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      CrudCarregando<T>() => const Center(child: CircularProgressIndicator()),
      CrudVazio<T>() => _mensagem(context, iconeVazio, mensagemVazia),
      CrudErro<T>(:final mensagem) =>
        _mensagem(context, Icons.error_outline, mensagem, botao: aoTentarNovamente),
      CrudCarregado<T>(:final itens) => ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
          itemCount: itens.length,
          itemBuilder: (context, i) => itemBuilder(context, itens[i]),
        ),
    };
  }

  // listview pro refresh funcionar
  Widget _mensagem(BuildContext context, IconData icone, String texto, {VoidCallback? botao}) {
    final cor = Theme.of(context).colorScheme.outline;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 80),
        Icon(icone, size: 64, color: cor),
        const SizedBox(height: 16),
        Text(texto, textAlign: TextAlign.center, style: TextStyle(color: cor)),
        if (botao != null)
          Center(
            child: TextButton(onPressed: botao, child: const Text('Tentar novamente')),
          ),
      ],
    );
  }
}
