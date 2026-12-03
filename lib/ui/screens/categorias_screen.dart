import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/categoria_cubit.dart';
import '../../cubits/crud_state.dart';
import '../../data/models/categoria.dart';
import '../widgets/dialogos.dart';
import '../widgets/estado_lista.dart';
import '../widgets/sync_indicator.dart';
import 'categoria_form_screen.dart';

class CategoriasScreen extends StatelessWidget {
  const CategoriasScreen({super.key});

  Future<void> _excluir(BuildContext context, Categoria categoria) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir categoria',
      mensagem: 'Excluir a categoria "${categoria.nome}"?',
    );
    if (!ok || !context.mounted) return;
    final erro = await context.read<CategoriaCubit>().remover(categoria.id);
    if (erro != null && context.mounted) mostrarMensagem(context, erro);
  }

  void _abrirForm(BuildContext context, [Categoria? categoria]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CategoriaFormScreen(categoria: categoria)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Categorias'), actions: const [SyncIndicator()]),
      body: BlocBuilder<CategoriaCubit, CrudState<Categoria>>(
        builder: (context, state) => EstadoLista<Categoria>(
          state: state,
          iconeVazio: Icons.label_outline,
          mensagemVazia: 'Nenhuma categoria cadastrada.',
          aoTentarNovamente: () =>
              context.read<CategoriaCubit>().carregar(mostrarCarregando: true),
          itemBuilder: (context, c) => Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Color(c.cor)),
              title: Text(c.nome),
              onTap: () => _abrirForm(context, c),
              trailing: IconButton(
                tooltip: 'Excluir',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _excluir(context, c),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova categoria'),
      ),
    );
  }
}
