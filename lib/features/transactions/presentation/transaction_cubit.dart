import 'package:finora/features/transactions/data/transaction_repository.dart';
import 'package:finora/features/transactions/domain/transaction.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TransactionState {
  const TransactionState({
    this.items = const [],
    this.loading = false,
    this.error,
  });
  final List<Transaction> items;
  final bool loading;
  final String? error;
  int get income => items
      .where((item) => item.kind == TransactionKind.income)
      .fold(0, (sum, item) => sum + item.amountPaise);
  int get expenses => items
      .where((item) => item.kind == TransactionKind.expense)
      .fold(0, (sum, item) => sum + item.amountPaise);
}

class TransactionCubit extends Cubit<TransactionState> {
  TransactionCubit(this._repository) : super(const TransactionState());
  final TransactionRepository _repository;

  Future<void> load() async {
    emit(TransactionState(items: state.items, loading: true));
    try {
      final items = await _repository.list();
      if (!isClosed) emit(TransactionState(items: List.unmodifiable(items)));
    } on Exception {
      if (!isClosed) {
        emit(
          TransactionState(
            items: state.items,
            error: 'Could not load transactions. Please retry.',
          ),
        );
      }
    }
  }

  Future<bool> add(Transaction transaction) async {
    try {
      await _repository.add(transaction);
      if (!isClosed) await load();
      return true;
    } on Exception {
      return false;
    }
  }
}
