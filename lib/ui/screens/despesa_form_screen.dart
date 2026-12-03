import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/formatadores.dart';
import '../../cubits/despesa_cubit.dart';
import '../../data/models/categoria.dart';
import '../../data/models/despesa.dart';
import '../../data/models/participante.dart';
import '../widgets/comprovante_imagem.dart';
import '../widgets/dialogos.dart';

// cadastro/edição de despesa
class DespesaFormScreen extends StatefulWidget {
  const DespesaFormScreen({
    super.key,
    required this.viagemId,
    required this.participantes,
    required this.categorias,
    required this.cubit,
    this.despesa,
  });

  final String viagemId;
  final Despesa? despesa;
  final List<Participante> participantes;
  final List<Categoria> categorias;
  final DespesaCubit cubit;

  @override
  State<DespesaFormScreen> createState() => _DespesaFormScreenState();
}

class _DespesaFormScreenState extends State<DespesaFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _descricao = TextEditingController(text: widget.despesa?.descricao);
  late final _valor = TextEditingController(
    text: widget.despesa?.valor.toStringAsFixed(2).replaceAll('.', ','),
  );
  late DateTime _data = widget.despesa?.data ?? DateTime.now();
  late String? _categoriaId = widget.despesa?.categoriaId ?? widget.categorias.first.id;
  late String? _participanteId =
      widget.despesa?.participanteId ?? widget.participantes.first.id;
  late String? _fotoLocal = widget.despesa?.fotoLocal;
  late String? _comprovanteUrl = widget.despesa?.comprovanteUrl;
  bool _salvando = false;

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  // pega a foto e salva uma cópia no app
  Future<void> _escolherFoto(ImageSource origem) async {
    try {
      final foto = await ImagePicker().pickImage(
        source: origem,
        imageQuality: 70,
        maxWidth: 1600,
      );
      if (foto == null) return; // cancelou

      final documentos = await getApplicationDocumentsDirectory();
      final pasta = Directory(p.join(documentos.path, 'comprovantes'));
      await pasta.create(recursive: true);
      final destino = p.join(pasta.path, '${const Uuid().v4()}.jpg');
      await File(foto.path).copy(destino);

      setState(() {
        _fotoLocal = destino;
        _comprovanteUrl = null; // envia na próxima sync
      });
    } catch (e) {
      if (mounted) mostrarMensagem(context, 'Não foi possível obter a foto: $e');
    }
  }

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (data != null) setState(() => _data = data);
  }

  Future<void> _salvar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _salvando = true);

    final despesa = Despesa(
      id: widget.despesa?.id ?? const Uuid().v4(),
      viagemId: widget.viagemId,
      categoriaId: _categoriaId!,
      participanteId: _participanteId!,
      descricao: _descricao.text.trim(),
      valor: lerValor(_valor.text)!,
      data: _data,
      comprovanteUrl: _comprovanteUrl,
      fotoLocal: _fotoLocal,
    );
    final erro = await widget.cubit.salvar(despesa);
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
    final temFoto = _fotoLocal != null || _comprovanteUrl != null;

    return Scaffold(
      appBar: AppBar(title: Text(widget.despesa == null ? 'Nova despesa' : 'Editar despesa')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ComprovanteImagem(
                fotoLocal: _fotoLocal,
                comprovanteUrl: _comprovanteUrl,
                altura: 200,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _escolherFoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera),
                    label: const Text('Câmera'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _escolherFoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeria'),
                  ),
                ),
              ],
            ),
            if (temFoto)
              TextButton.icon(
                onPressed: () => setState(() {
                  _fotoLocal = null;
                  _comprovanteUrl = null;
                }),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remover foto'),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descricao,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Descrição', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe a descrição' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _valor,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Valor',
                prefixText: r'R$ ',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final valor = lerValor(v ?? '');
                if (valor == null || valor <= 0) return 'Informe um valor maior que zero';
                return null;
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _escolherData,
              icon: const Icon(Icons.event),
              label: Text('Data: ${formatarData(_data)}'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _categoriaId,
              decoration: const InputDecoration(labelText: 'Categoria', border: OutlineInputBorder()),
              items: [
                for (final c in widget.categorias)
                  DropdownMenuItem(
                    value: c.id,
                    child: Row(
                      children: [
                        CircleAvatar(radius: 8, backgroundColor: Color(c.cor)),
                        const SizedBox(width: 8),
                        Text(c.nome),
                      ],
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _categoriaId = v),
              validator: (v) => v == null ? 'Escolha a categoria' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _participanteId,
              decoration: const InputDecoration(labelText: 'Quem pagou', border: OutlineInputBorder()),
              items: [
                for (final participante in widget.participantes)
                  DropdownMenuItem(value: participante.id, child: Text(participante.nome)),
              ],
              onChanged: (v) => setState(() => _participanteId = v),
              validator: (v) => v == null ? 'Escolha quem pagou' : null,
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
