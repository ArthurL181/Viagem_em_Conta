import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../cubits/categoria_cubit.dart';
import '../../data/models/categoria.dart';
import '../../data/remote/auth_service.dart';
import '../widgets/dialogos.dart';

class CategoriaFormScreen extends StatefulWidget {
  const CategoriaFormScreen({super.key, this.categoria});

  final Categoria? categoria;

  @override
  State<CategoriaFormScreen> createState() => _CategoriaFormScreenState();
}

class _CategoriaFormScreenState extends State<CategoriaFormScreen> {
  static const _paleta = [
    0xFFE53935, 0xFFFB8C00, 0xFFFDD835, 0xFF43A047, 0xFF00897B, 0xFF1E88E5,
    0xFF3949AB, 0xFF8E24AA, 0xFFD81B60, 0xFF6D4C41, 0xFF546E7A,
  ];

  final _form = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.categoria?.nome);
  late int _cor = widget.categoria?.cor ?? _paleta.first;
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    final erro = await context.read<CategoriaCubit>().salvar(Categoria(
          id: widget.categoria?.id ?? const Uuid().v4(),
          usuarioId: context.read<AuthService>().sessao!.usuarioId,
          nome: _nome.text.trim(),
          cor: _cor,
        ));
    if (!mounted) return;
    if (erro != null) {
      setState(() => _salvando = false);
      mostrarMensagem(context, erro);
    } else {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.categoria == null ? 'Nova categoria' : 'Editar categoria')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 16),
            const Text('Cor'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final cor in _paleta)
                  GestureDetector(
                    onTap: () => setState(() => _cor = cor),
                    child: CircleAvatar(
                      radius: 20,
                      backgroundColor: Color(cor),
                      child: _cor == cor ? const Icon(Icons.check, color: Colors.white) : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: const Icon(Icons.save),
              label: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
