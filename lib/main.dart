import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'cubits/auth_cubit.dart';
import 'cubits/categoria_cubit.dart';
import 'cubits/sync_cubit.dart';
import 'cubits/viagem_cubit.dart';
import 'data/local/app_database.dart';
import 'data/remote/api_client.dart';
import 'data/remote/auth_service.dart';
import 'data/repositories/categoria_repository.dart';
import 'data/repositories/despesa_repository.dart';
import 'data/repositories/participante_repository.dart';
import 'data/repositories/viagem_repository.dart';
import 'data/sync/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  // dados
  final banco = AppDatabase.instance;
  final auth = AuthService();
  final api = ApiClient(auth);
  final syncCubit = SyncCubit(SyncService(banco, api), Connectivity());

  // ao salvar algo, tenta sincronizar
  final viagens = ViagemRepository(banco, syncCubit.sincronizar);
  final participantes = ParticipanteRepository(banco, syncCubit.sincronizar);
  final categorias = CategoriaRepository(banco, syncCubit.sincronizar);
  final despesas = DespesaRepository(banco, syncCubit.sincronizar);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: auth),
        RepositoryProvider.value(value: api),
        RepositoryProvider.value(value: viagens),
        RepositoryProvider.value(value: participantes),
        RepositoryProvider.value(value: categorias),
        RepositoryProvider.value(value: despesas),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: syncCubit),
          BlocProvider(create: (_) => AuthCubit(auth, banco, categorias, syncCubit)..iniciar()),
          BlocProvider(create: (_) => ViagemCubit(viagens, auth)),
          BlocProvider(create: (_) => CategoriaCubit(categorias, auth)),
        ],
        child: const ViagemEmContaApp(),
      ),
    ),
  );
}
