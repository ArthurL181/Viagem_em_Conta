import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'cubits/auth_cubit.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/viagens_screen.dart';

class ViagemEmContaApp extends StatelessWidget {
  const ViagemEmContaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Viagem em Conta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // tela inicial conforme o login
      home: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) => switch (state) {
          AuthVerificando() => const Scaffold(body: Center(child: CircularProgressIndicator())),
          AuthLogado() => const ViagensScreen(),
          AuthDeslogado() || AuthProcessando() => const LoginScreen(),
        },
      ),
    );
  }
}
