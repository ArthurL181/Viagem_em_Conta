import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubits/sync_cubit.dart';
import 'dialogos.dart';

// ícone de sincronização
class SyncIndicator extends StatelessWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncCubit, SyncState>(
      builder: (context, s) {
        if (s.sincronizando) {
          return const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        final IconData icone;
        final String dica;
        if (!s.online) {
          icone = Icons.cloud_off;
          dica = 'Offline: ${s.pendentes} alteração(ões) aguardando envio';
        } else if (s.erro != null) {
          icone = Icons.sync_problem;
          dica = s.erro!;
        } else if (s.pendentes > 0) {
          icone = Icons.cloud_upload_outlined;
          dica = '${s.pendentes} alteração(ões) pendente(s)';
        } else {
          icone = Icons.cloud_done_outlined;
          dica = 'Tudo sincronizado';
        }

        return IconButton(
          tooltip: dica,
          icon: Badge(
            isLabelVisible: s.pendentes > 0,
            label: Text('${s.pendentes}'),
            child: Icon(icone),
          ),
          onPressed: () {
            context.read<SyncCubit>().sincronizar();
            mostrarMensagem(context, dica);
          },
        );
      },
    );
  }
}
