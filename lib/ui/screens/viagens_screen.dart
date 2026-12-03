import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/formatadores.dart';
import '../../cubits/auth_cubit.dart';
import '../../cubits/categoria_cubit.dart';
import '../../cubits/crud_state.dart';
import '../../cubits/sync_cubit.dart';
import '../../cubits/viagem_cubit.dart';
import '../../data/models/viagem.dart';
import '../widgets/dialogos.dart';
import '../widgets/estado_lista.dart';
import '../widgets/sync_indicator.dart';
import 'categorias_screen.dart';
import 'viagem_detalhe_screen.dart';
import 'viagem_form_screen.dart';

// tela de viagens
class ViagensScreen extends StatefulWidget {
  const ViagensScreen({super.key});

  @override
  State<ViagensScreen> createState() => _ViagensScreenState();
}

class _ViagensScreenState extends State<ViagensScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ViagemCubit>().carregar(mostrarCarregando: true);
    context.read<CategoriaCubit>().carregar(mostrarCarregando: true);
  }

  Future<void> _sair() async {
    final pendentes = context.read<SyncCubit>().state.pendentes;
    final ok = await confirmar(
      context,
      titulo: 'Sair da conta',
      acao: 'Sair',
      mensagem: pendentes > 0
          ? 'Há $pendentes alteração(ões) ainda não sincronizada(s), que serão perdidas. Sair mesmo assim?'
          : 'Deseja sair da sua conta?',
    );
    if (!ok || !mounted) return;
    await context.read<AuthCubit>().sair();
  }

  @override
  Widget build(BuildContext context) {
    // recarrega depois de sincronizar
    return BlocListener<SyncCubit, SyncState>(
      listenWhen: (antes, agora) => antes.sincronizando && !agora.sincronizando,
      listener: (context, _) {
        context.read<ViagemCubit>().carregar();
        context.read<CategoriaCubit>().carregar();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Minhas viagens'),
          actions: [
            const SyncIndicator(),
            PopupMenuButton<String>(
              onSelected: (opcao) {
                if (opcao == 'categorias') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CategoriasScreen()),
                  );
                } else if (opcao == 'sair') {
                  _sair();
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'categorias', child: Text('Categorias')),
                PopupMenuItem(value: 'sair', child: Text('Sair')),
              ],
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            final viagens = context.read<ViagemCubit>();
            await context.read<SyncCubit>().sincronizar();
            await viagens.carregar();
          },
          child: BlocBuilder<ViagemCubit, CrudState<Viagem>>(
            builder: (context, state) => EstadoLista<Viagem>(
              state: state,
              iconeVazio: Icons.flight_takeoff,
              mensagemVazia: 'Nenhuma viagem cadastrada.\nToque em "Nova viagem" para começar.',
              aoTentarNovamente: () =>
                  context.read<ViagemCubit>().carregar(mostrarCarregando: true),
              itemBuilder: (context, viagem) => _ViagemCard(viagem: viagem),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ViagemFormScreen()),
          ),
          icon: const Icon(Icons.add),
          label: const Text('Nova viagem'),
        ),
      ),
    );
  }
}

class _ViagemCard extends StatelessWidget {
  const _ViagemCard({required this.viagem});

  final Viagem viagem;

  Future<void> _excluir(BuildContext context) async {
    final ok = await confirmar(
      context,
      titulo: 'Excluir viagem',
      mensagem: 'A viagem "${viagem.nome}" será removida junto com seus participantes e despesas.',
    );
    if (!ok || !context.mounted) return;
    final erro = await context.read<ViagemCubit>().remover(viagem.id);
    if (erro != null && context.mounted) mostrarMensagem(context, erro);
  }

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final corGasto = viagem.excedeuOrcamento ? cores.error : cores.primary;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ViagemDetalheScreen(viagemId: viagem.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(viagem.nome, style: Theme.of(context).textTheme.titleMedium),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (opcao) {
                      if (opcao == 'editar') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ViagemFormScreen(viagem: viagem)),
                        );
                      } else {
                        _excluir(context);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'editar', child: Text('Editar')),
                      PopupMenuItem(value: 'excluir', child: Text('Excluir')),
                    ],
                  ),
                ],
              ),
              Text(
                '${viagem.destino} • ${formatarData(viagem.dataInicio)} a ${formatarData(viagem.dataFim)}',
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: LinearProgressIndicator(
                  value: viagem.percentualGasto.clamp(0.0, 1.0).toDouble(),
                  color: corGasto,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${formatarMoeda(viagem.totalGasto)} de ${formatarMoeda(viagem.orcamento)}',
                style: TextStyle(color: corGasto, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
