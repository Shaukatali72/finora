import 'dart:async';

import 'package:finora/features/transactions/data/transaction_repository.dart';
import 'package:finora/features/transactions/presentation/dashboard.dart';
import 'package:finora/features/transactions/presentation/transaction_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  const url = String.fromEnvironment('FINORA_API_URL');
  runApp(
    FinoraApp(
      repository: url.isEmpty
          ? DemoTransactionRepository()
          : const ApiTransactionRepository(url),
      demo: url.isEmpty,
    ),
  );
}

class FinoraApp extends StatelessWidget {
  const FinoraApp({required this.repository, this.demo = true, super.key});
  final TransactionRepository repository;
  final bool demo;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = TransactionCubit(repository);
      unawaited(cubit.load());
      return cubit;
    },
    child: MaterialApp(
      title: 'Finora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff236044),
          surface: const Color(0xfff6f7f0),
        ),
        scaffoldBackgroundColor: const Color(0xfff6f7f0),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: Dashboard(demo: demo),
    ),
  );
}
