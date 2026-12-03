import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/remote/api_client.dart';

// foto do comprovante (local ou do storage)
class ComprovanteImagem extends StatelessWidget {
  const ComprovanteImagem({
    super.key,
    this.fotoLocal,
    this.comprovanteUrl,
    this.altura = 220,
  });

  final String? fotoLocal;
  final String? comprovanteUrl;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final local = fotoLocal;
    if (local != null && File(local).existsSync()) {
      return Image.file(File(local), height: altura, width: double.infinity, fit: BoxFit.cover);
    }

    final remoto = comprovanteUrl;
    if (remoto != null) {
      final api = context.read<ApiClient>();
      return FutureBuilder<Map<String, String>>(
        future: api.cabecalhos(tipo: null),
        builder: (context, snapshot) {
          if (snapshot.hasError) return _aviso(context, 'Comprovante indisponível offline');
          if (!snapshot.hasData) {
            return SizedBox(height: altura, child: const Center(child: CircularProgressIndicator()));
          }
          return Image.network(
            api.urlComprovante(remoto),
            headers: snapshot.data,
            height: altura,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, _, __) => _aviso(context, 'Comprovante indisponível offline'),
          );
        },
      );
    }

    return _aviso(context, 'Sem comprovante');
  }

  Widget _aviso(BuildContext context, String texto) {
    final cores = Theme.of(context).colorScheme;
    return Container(
      height: altura,
      width: double.infinity,
      color: cores.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_outlined, size: 48, color: cores.outline),
          const SizedBox(height: 8),
          Text(texto, style: TextStyle(color: cores.outline)),
        ],
      ),
    );
  }
}
