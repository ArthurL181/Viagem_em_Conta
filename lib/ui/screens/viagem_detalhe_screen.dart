import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/formatadores.dart';
import '../../cubits/categoria_cubit.dart';
import '../../cubits/crud_state.dart';
import '../../cubits/despesa_cubit.dart';
import '../../cubits/participante_cubit.dart';
import '../../cubits/sync_cubit.dart';
import '../../cubits/viagem_cubit.dart';
import '../../data/models/categoria.dart';
import '../../data/models/despesa.dart';
import '../../data/models/participante.dart';
import '../../data/models/viagem.dart';
import '../../data/repositories/despesa_repository.dart';
import '../../data/repositories/participante_repository.dart';
import '../widgets/dialogos.dart';
import '../widgets/estado_lista.dart';
import '../widgets/sync_indicator.dart';
import 'despesa_detalhe_screen.dart';
import 'despesa_form_screen.dart';
import 'participante_form_screen.dart';

// detalhe da viagem com abas de despesas e participantes
class ViagemDetalheScreen extends StatelessWidget {
  const ViagemDetalheScreen({super.key, required this.viagemId});

  final String viagemId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (c) => ParticipanteCubit(c.read<ParticipanteRepository>(), viagemId)..carregar(),
        ),
        BlocProvider(
          create: (c) => DespesaCubit(c.read<DespesaRepository>(), viagemId)..carregar(),
        ),
      ],
      child: _DetalheView(viagemId: viagemId),
    );
  }
}

class _DetalheView extends StatefulWidget {
  const _DetalheView({required this.viagemId});

  final String viagemId;

  @override
  State<_DetalheView> createState() => _DetalheViewState();
}

class _DetalheViewState extends State<_DetalheView> with SingleTickerProviderStateMixin {
  late final TabController _abas;

  @override
  void initState() {
    super.initState();
    _abas = TabController(length: 2, vsync: this);
    _abas.addListener(() => setState(() {})); // atualiza o botão da aba
  }

  @override
  void dispose() {
    _abas.dispose();
    super.dispose();
  }

  // recarrega viagem, despesas e participantes
  void _recarregarTudo() {
    context.read<DespesaCubit>().carregar();
    context.read<ParticipanteCubit>().carregar();
    context.read<ViagemCubit>().carregar();
  }

  Future<void> _abrirFormDespesa([Despesa? despesa]) async {
    final participantes = context.read<ParticipanteCubit>().state;
    final categorias = context.read<CategoriaCubit>().state;

    if (participantes is! CrudCarregado<Participante>) {
      mostrarMensagem(context, 'Cadastre ao menos um participante antes de lançar despesas.');
      _abas.animateTo(1);
      return;
    }
    if (categorias is! CrudCarregado<Categoria>) {
      mostrarMensagem(context, 'Cadastre ao menos uma categoria (menu Categorias).');
      return;
    }

    final salvou = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DespesaFormScreen(
          viagemId: widget.viagemId,
          despesa: despesa,
          participantes: participantes.itens,
          categorias: categorias.itens,
          cubit: context.read<DespesaCubit>(),
        ),
      ),
    );
    if (salvou == true && mounted) _recarregarTudo();
  }

  Future<void> _verDespesa(Despesa despesa) async {
    final acao = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DespesaDetalheScreen(despesa: despesa)),
    );
    if (!mounted) return;
    if (acao == 'editar') {
      await _abrirFormDespesa(despesa);
    } else if (acao == 'excluir') {
      final erro = await context.read<DespesaCubit>().remover(despesa.id);
      if (!mounted) return;
      if (erro != null) {
        mostrarMensagem(context, erro);
      } else {
        _recarregarTudo();
      }
    }
  }

  Future<void> _abrirFormParticipante([Participante? participante]) async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ParticipanteFormScreen(
          viagemId: widget.viagemId,
          participante: participante,
          cubit: context.read<ParticipanteCubit>(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viagem = context.select<ViagemCubit, Viagem?>((cubit) {
      final s = cubit.state;
      if (s is! CrudCarregado<Viagem>) return null;
      return s.itens.where((v) => v.id == widget.viagemId).firstOrNull;
    });

    if (viagem == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Viagem não encontrada.')),
      );
    }

    return BlocListener<SyncCubit, SyncState>(
      listenWhen: (antes, agora) => antes.sincronizando && !agora.sincronizando,
      listener: (context, _) => _recarregarTudo(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(viagem.nome),
          actions: const [SyncIndicator()],
          bottom: TabBar(
            controller: _abas,
            tabs: const [
              Tab(icon: Icon(Icons.receipt_long), text: 'Despesas'),
              Tab(icon: Icon(Icons.group), text: 'Participantes'),
            ],
          ),
        ),
        body: Column(
          children: [
            _ResumoViagem(viagem: viagem),
            Expanded(
              child: TabBarView(
                controller: _abas,
                children: [
                  _DespesasAba(aoAbrir: _verDespesa),
                  _ParticipantesAba(aoEditar: _abrirFormParticipante),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: _abas.index == 0
            ? FloatingActionButton.extended(
                onPressed: () => _abrirFormDespesa(),
                icon: const Icon(Icons.add_a_photo),
                label: const Text('Nova despesa'),
              )
            : FloatingActionButton.extended(
                onPressed: () => _abrirFormParticipante(),
                icon: const Icon(Icons.person_add),
                label: const Text('Novo participante'),
              ),
      ),
    );
  }
}

class _ResumoViagem extends StatelessWidget {
  const _ResumoViagem({required this.viagem});

  final Viagem viagem;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;
    final restante = viagem.orcamento - viagem.totalGasto;
    final cor = viagem.excedeuOrcamento ? cores.error : cores.primary;

    return Container(
      width: double.infinity,
      color: cores.surfaceContainerHighest,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${viagem.destino} • ${formatarData(viagem.dataInicio)} a ${formatarData(viagem.dataFim)}',
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: viagem.percentualGasto.clamp(0.0, 1.0).toDouble(),
            color: cor,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 6),
          Text(
            'Gasto ${formatarMoeda(viagem.totalGasto)} de ${formatarMoeda(viagem.orcamento)}',
            style: TextStyle(fontWeight: FontWeight.w600, color: cor),
          ),
          Text(
            restante >= 0
                ? 'Restam ${formatarMoeda(restante)}'
                : 'Orçamento excedido em ${formatarMoeda(-restante)}',
          ),
        ],
      ),
    );
  }
}

class _DespesasAba extends StatelessWidget {
  const _DespesasAba({required this.aoAbrir});

  final void Function(Despesa) aoAbrir;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DespesaCubit, CrudState<Despesa>>(
      builder: (context, state) => EstadoLista<Despesa>(
        state: state,
        iconeVazio: Icons.receipt_long_outlined,
        mensagemVazia: 'Nenhuma despesa registrada nesta viagem.',
        aoTentarNovamente: () => context.read<DespesaCubit>().carregar(mostrarCarregando: true),
        itemBuilder: (context, d) => Card(
          child: ListTile(
            onTap: () => aoAbrir(d),
            leading: CircleAvatar(
              backgroundColor: Color(d.categoriaCor ?? 0xFF9E9E9E),
              foregroundColor: Colors.white,
              child: Icon(d.temComprovante ? Icons.photo_camera : Icons.receipt),
            ),
            title: Text(d.descricao),
            subtitle: Text(
              '${d.categoriaNome ?? '-'} • pago por ${d.participanteNome ?? '-'}\n${formatarData(d.data)}',
            ),
            isThreeLine: true,
            trailing: Text(
              formatarMoeda(d.valor),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}

class _ParticipantesAba extends StatelessWidget {
  const _ParticipantesAba({required this.aoEditar});

  final void Function(Participante) aoEditar;

  Future<void> _excluir(BuildContext context, Participante p) async {
    final ok = await confirmar(
      context,
      titulo: 'Remover participante',
      mensagem: 'Remover ${p.nome} desta viagem?',
    );
    if (!ok || !context.mounted) return;
    final erro = await context.read<ParticipanteCubit>().remover(p.id);
    if (erro != null && context.mounted) mostrarMensagem(context, erro);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ParticipanteCubit, CrudState<Participante>>(
      builder: (context, state) => EstadoLista<Participante>(
        state: state,
        iconeVazio: Icons.group_outlined,
        mensagemVazia: 'Nenhum participante.\nAdicione quem vai nesta viagem.',
        aoTentarNovamente: () =>
            context.read<ParticipanteCubit>().carregar(mostrarCarregando: true),
        itemBuilder: (context, p) => Card(
          child: ListTile(
            leading: CircleAvatar(child: Text(p.nome.characters.first.toUpperCase())),
            title: Text(p.nome),
            subtitle: Text(
              'Pagou ${formatarMoeda(p.totalPago)}'
              '${p.telefone == null || p.telefone!.isEmpty ? '' : ' • ${p.telefone}'}',
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (opcao) => opcao == 'editar' ? aoEditar(p) : _excluir(context, p),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'editar', child: Text('Editar')),
                PopupMenuItem(value: 'excluir', child: Text('Excluir')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
