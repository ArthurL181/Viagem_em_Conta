import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../cubits/participante_cubit.dart';
import '../../data/models/participante.dart';
import '../widgets/dialogos.dart';

class ParticipanteFormScreen extends StatefulWidget {
  const ParticipanteFormScreen({
    super.key,
    required this.viagemId,
    required this.cubit,
    this.participante,
  });

  final String viagemId;
  final Participante? participante;
  final ParticipanteCubit cubit;

  @override
  State<ParticipanteFormScreen> createState() => _ParticipanteFormScreenState();
}

class _ParticipanteFormScreenState extends State<ParticipanteFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.participante?.nome);
  late final _telefone = TextEditingController(text: widget.participante?.telefone);
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _telefone.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    final telefone = _telefone.text.trim();
    final erro = await widget.cubit.salvar(Participante(
      id: widget.participante?.id ?? const Uuid().v4(),
      viagemId: widget.viagemId,
      nome: _nome.text.trim(),
      telefone: telefone.isEmpty ? null : telefone,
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
      appBar: AppBar(
        title: Text(widget.participante == null ? 'Novo participante' : 'Editar participante'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _telefone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefone (opcional)',
                border: OutlineInputBorder(),
              ),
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
