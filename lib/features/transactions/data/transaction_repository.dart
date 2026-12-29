import 'dart:convert';

import 'package:finora/features/transactions/domain/transaction.dart';
import 'package:http/http.dart' as http;

abstract interface class TransactionRepository {
  Future<List<Transaction>> list();
  Future<void> add(Transaction transaction);
}

class DemoTransactionRepository implements TransactionRepository {
  final _items = [
    Transaction(
      merchant: 'Studio salary',
      amountPaise: 6250000,
      kind: TransactionKind.income,
      category: 'Salary',
      date: DateTime(2026, 12, 28),
    ),
    Transaction(
      merchant: 'The Daily Grind',
      amountPaise: 48000,
      kind: TransactionKind.expense,
      category: 'Food',
      date: DateTime(2026, 12, 27),
    ),
    Transaction(
      merchant: 'Metro commute',
      amountPaise: 125000,
      kind: TransactionKind.expense,
      category: 'Transport',
      date: DateTime(2026, 12, 26),
    ),
    Transaction(
      merchant: 'Market groceries',
      amountPaise: 289950,
      kind: TransactionKind.expense,
      category: 'Shopping',
      date: DateTime(2026, 12, 25),
    ),
  ];

  @override
  Future<List<Transaction>> list() async => List.unmodifiable(_items);

  @override
  Future<void> add(Transaction transaction) async =>
      _items.insert(0, transaction);
}

class ApiTransactionRepository implements TransactionRepository {
  const ApiTransactionRepository(this.baseUrl);
  final String baseUrl;
  Map<String, String> get _headers {
    const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
    return {
      'Content-Type': 'application/json',
      if (token.isNotEmpty && Uri.parse(baseUrl).scheme == 'https')
        'Authorization': 'Bearer $token',
    };
  }

  Uri get _endpoint =>
      Uri.parse('${baseUrl.replaceFirst(RegExp(r'/+$'), '')}/transactions');

  @override
  Future<List<Transaction>> list() async {
    final response = await http
        .get(_endpoint, headers: _headers)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw const FormatException('Unable to load transactions');
    }
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Transaction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> add(Transaction transaction) async {
    final response = await http
        .post(
          _endpoint,
          headers: _headers,
          body: jsonEncode(transaction.toJson()),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 201) {
      throw const FormatException('Unable to save transaction');
    }
  }
}
