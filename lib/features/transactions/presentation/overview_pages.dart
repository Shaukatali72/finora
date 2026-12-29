import 'package:finora/features/transactions/domain/transaction.dart';
import 'package:finora/features/transactions/presentation/transaction_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _green = Color(0xff173e31);

Map<String, int> spendingByCategory(List<Transaction> items) {
  final totals = <String, int>{};
  for (final item in items.where(
    (item) => item.kind == TransactionKind.expense,
  )) {
    totals.update(
      item.category,
      (value) => value + item.amountPaise,
      ifAbsent: () => item.amountPaise,
    );
  }
  return Map.fromEntries(
    totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
  );
}

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});
  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  String _query = '';
  TransactionKind? _kind;
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<TransactionCubit, TransactionState>(
    builder: (context, state) {
      final items = state.items
          .where(
            (item) =>
                (_kind == null || item.kind == _kind) &&
                '${item.merchant} ${item.category}'.toLowerCase().contains(
                  _query.toLowerCase(),
                ),
          )
          .toList();
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Transactions',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('transaction-search'),
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search merchant or category',
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _kind == null,
                onSelected: (_) => setState(() => _kind = null),
              ),
              for (final kind in TransactionKind.values)
                ChoiceChip(
                  label: Text(
                    kind == TransactionKind.income ? 'Income' : 'Expense',
                  ),
                  selected: _kind == kind,
                  onSelected: (_) => setState(() => _kind = kind),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('${items.length} transactions'),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text('No matching transactions.'),
            ),
          for (final item in items)
            Card(
              elevation: 0,
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(
                    item.kind == TransactionKind.income
                        ? Icons.south_west
                        : Icons.north_east,
                  ),
                ),
                title: Text(
                  item.merchant,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${item.category} · ${item.date.day}/${item.date.month}',
                ),
                trailing: Text(
                  '${item.kind == TransactionKind.income ? '+' : '-'}${formatMoney(item.amountPaise)}',
                ),
              ),
            ),
        ],
      );
    },
  );
}

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});
  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  int _budget = 2000000;
  Future<void> _edit() async {
    var input = (_budget ~/ 100).toString();
    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Monthly budget'),
        content: TextFormField(
          initialValue: input,
          onChanged: (value) => input = value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Budget amount',
            prefixText: '₹ ',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = parseMoney(input);
              if (value != null) Navigator.pop(context, value);
            },
            child: const Text('Save budget'),
          ),
        ],
      ),
    );
    if (mounted && amount != null) setState(() => _budget = amount);
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<TransactionCubit, TransactionState>(
    builder: (context, state) {
      final categories = spendingByCategory(state.items);
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Budget overview',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            color: const Color(0xffe1ead9),
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Remaining budget'),
                  Text(
                    formatMoney(_budget - state.expenses),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: _green,
                    ),
                  ),
                  Text('of ${formatMoney(_budget)}'),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (state.expenses / _budget).clamp(0, 1).toDouble(),
                  ),
                  TextButton(
                    onPressed: _edit,
                    child: const Text('Edit budget'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Category spending',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Includes all loaded transactions; budget is session-only.',
          ),
          for (final category in categories.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(category.key)),
                      Text(formatMoney(category.value)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (category.value / _budget).clamp(0, 1).toDouble(),
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<TransactionCubit, TransactionState>(
    builder: (context, state) {
      final categories = spendingByCategory(state.items);
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Spending analysis',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            color: _green,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total spending',
                    style: TextStyle(color: Colors.white70),
                  ),
                  Text(
                    formatMoney(state.expenses),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Spending by category',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          for (final category in categories.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(category.key)),
                      Text(formatMoney(category.value)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: state.expenses == 0
                        ? 0
                        : category.value / state.expenses,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (categories.isNotEmpty)
            Card(
              color: const Color(0xffe1ead9),
              elevation: 0,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Spending insight',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${categories.entries.first.key} is your largest recorded expense category.',
                    ),
                    const Text(
                      'Calculated from your entries, not AI-generated advice.',
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}
