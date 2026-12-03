import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../core/formatadores.dart';
import '../../cubits/viagem_cubit.dart';
import '../../data/models/viagem.dart';
import '../../data/remote/auth_service.dart';
import '../widgets/dialogos.dart';

// cadastro/edição de viagem
class ViagemFormScreen extends StatefulWidget {
  const ViagemFormScreen({super.key, this.viagem});

  final Viagem? viagem;

  @override
  State<ViagemFormScreen> createState() => _ViagemFormScreenState();
}

class _ViagemFormScreenState extends State<ViagemFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.viagem?.nome);
  late final _destino = TextEditingController(text: widget.viagem?.destino);
  late final _orcamento = TextEditingController(
    text: widget.viagem?.orcamento.toStringAsFixed(2).replaceAll('.', ','),
  );
  late DateTime? _inicio = widget.viagem?.dataInicio;
  late DateTime? _fim = widget.viagem?.dataFim;
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    _destino.dispose();
    _orcamento.dispose();
    super.dispose();
  }

  Future<void> _escolherData({required bool inicio}) async {
    final atual = (inicio ? _inicio : _fim) ?? _inicio ?? DateTime.now();
    final data = await showDatePicker(
      context: context,
      initialDate: atual,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (data == null) return;
    setState(() {
      if (inicio) {
        _inicio = data;
      } else {
        _fim = data;
      }
    });
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    if (_inicio == null || _fim == null) {
      mostrarMensagem(context, 'Informe as datas de início e fim.');
      return;
    }
    if (_fim!.isBefore(_inicio!)) {
      mostrarMensagem(context, 'A data de fim não pode ser anterior à de início.');
      return;
    }

    setState(() => _salvando = true);
    final viagem = Viagem(
      id: widget.viagem?.id ?? const Uuid().v4(), // uuid
      usuarioId: context.read<AuthService>().sessao!.usuarioId,
      nome: _nome.text.trim(),
      destino: _destino.text.trim(),
      dataInicio: _inicio!,
      dataFim: _fim!,
      orcamento: lerValor(_orcamento.text)!,
    );
    final erro = await context.read<ViagemCubit>().salvar(viagem);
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
      appBar: AppBar(title: Text(widget.viagem == null ? 'Nova viagem' : 'Editar viagem')),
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
            const SizedBox(height: 12),
            TextFormField(
              controller: _destino,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Destino', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe o destino' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _escolherData(inicio: true),
                    icon: const Icon(Icons.event),
                    label: Text(_inicio == null ? 'Início' : formatarData(_inicio!)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _escolherData(inicio: false),
                    icon: const Icon(Icons.event_available),
                    label: Text(_fim == null ? 'Fim' : formatarData(_fim!)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _orcamento,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Orçamento',
                prefixText: r'R$ ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final valor = lerValor(v ?? '');
                if (valor == null || valor < 0) return 'Informe um valor válido';
                return null;
              },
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
