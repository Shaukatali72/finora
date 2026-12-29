import 'package:finora/features/transactions/domain/transaction.dart';
import 'package:finora/features/transactions/presentation/overview_pages.dart';
import 'package:finora/features/transactions/presentation/receipt_page.dart';
import 'package:finora/features/transactions/presentation/transaction_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

const _forest = Color(0xff173e31);
const _mint = Color(0xffdcebd7);

class Dashboard extends StatefulWidget {
  const Dashboard({required this.demo, super.key});
  final bool demo;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: (value) => setState(() => _tab = value),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Transactions',
        ),
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          label: 'Budget',
        ),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Analysis'),
      ],
    ),
    body: IndexedStack(
      index: _tab,
      children: [
        SafeArea(
          child: BlocBuilder<TransactionCubit, TransactionState>(
            builder: (context, state) => RefreshIndicator(
              onRefresh: context.read<TransactionCubit>().load,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Row(
                    children: [
                      const Icon(Icons.eco_rounded, color: _forest, size: 29),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'finora.',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: _forest,
                              ),
                        ),
                      ),
                      if (widget.demo) const Chip(label: Text('Demo data')),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Your money, in focus.',
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800, color: _forest),
                  ),
                  const SizedBox(height: 6),
                  const Text('A clearer picture of your everyday finances.'),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: _forest,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total balance',
                          style: TextStyle(color: _mint, fontSize: 15),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatMoney(state.income - state.expenses),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(color: Color(0xff527568)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _Total(
                                label: 'Income',
                                amount: state.income,
                                icon: Icons.south_west,
                              ),
                            ),
                            Expanded(
                              child: _Total(
                                label: 'Expenses',
                                amount: state.expenses,
                                icon: Icons.north_east,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: state.loading
                        ? null
                        : () async {
                            final cubit = context.read<TransactionCubit>();
                            await Navigator.of(context).push<void>(
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: cubit,
                                  child: const _TransactionForm(),
                                ),
                              ),
                            );
                          },
                    icon: const Icon(Icons.add),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Text('Add transaction'),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Recent activity',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  if (state.loading)
                    const Center(child: CircularProgressIndicator()),
                  if (state.error != null) ...[
                    Text(state.error!),
                    TextButton(
                      onPressed: context.read<TransactionCubit>().load,
                      child: const Text('Retry'),
                    ),
                  ],
                  if (!state.loading &&
                      state.error == null &&
                      state.items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No transactions yet. Add your first one.'),
                    ),
                  for (final item in state.items) _TransactionTile(item: item),
                ],
              ),
            ),
          ),
        ),
        const SafeArea(child: TransactionsPage()),
        const SafeArea(child: BudgetPage()),
        const SafeArea(child: AnalysisPage()),
      ],
    ),
  );
}

class _Total extends StatelessWidget {
  const _Total({required this.label, required this.amount, required this.icon});
  final String label;
  final int amount;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 16, color: _mint),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: _mint)),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        formatMoney(amount),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
    ],
  );
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.item});
  final Transaction item;
  @override
  Widget build(BuildContext context) {
    final income = item.kind == TransactionKind.income;
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _mint,
          foregroundColor: _forest,
          child: Icon(income ? Icons.south_west : Icons.north_east),
        ),
        title: Text(
          item.merchant,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.category} · ${item.date.day}/${item.date.month}',
        ),
        trailing: Text(
          '${income ? '+' : '-'}${formatMoney(item.amountPaise)}',
          style: TextStyle(
            color: income ? _forest : const Color(0xff413f3a),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TransactionForm extends StatefulWidget {
  const _TransactionForm();
  @override
  State<_TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<_TransactionForm> {
  final _form = GlobalKey<FormState>();
  final _merchant = TextEditingController();
  final _amount = TextEditingController();
  TransactionKind _kind = TransactionKind.expense;
  String _category = 'General';
  bool _saving = false;

  @override
  void dispose() {
    _merchant.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _receipt() async {
    final draft = await Navigator.of(context).push<ReceiptDraft>(
      MaterialPageRoute(builder: (_) => const ReceiptPage()),
    );
    if (!mounted || draft == null) return;
    setState(() {
      _merchant.text = draft.merchant;
      _amount.text =
          '${draft.amountPaise ~/ 100}.${(draft.amountPaise % 100).toString().padLeft(2, '0')}';
      _category = draft.category;
      _kind = TransactionKind.expense;
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final success = await context.read<TransactionCubit>().add(
      Transaction(
        merchant: _merchant.text.trim(),
        amountPaise: parseMoney(_amount.text)!,
        kind: _kind,
        category: _category,
        date: DateTime.now(),
      ),
    );
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New transaction')),
    body: SafeArea(
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Make every rupee count.',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: _forest),
            ),
            const SizedBox(height: 24),
            SegmentedButton<TransactionKind>(
              segments: const [
                ButtonSegment(
                  value: TransactionKind.expense,
                  label: Text('Expense'),
                  icon: Icon(Icons.north_east),
                ),
                ButtonSegment(
                  value: TransactionKind.income,
                  label: Text('Income'),
                  icon: Icon(Icons.south_west),
                ),
              ],
              selected: {_kind},
              onSelectionChanged: _saving
                  ? null
                  : (value) => setState(() => _kind = value.single),
            ),
            const SizedBox(height: 24),
            TextFormField(
              key: const Key('amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₹ ',
              ),
              validator: (value) => parseMoney(value ?? '') == null
                  ? 'Enter a positive amount'
                  : null,
            ),
            const SizedBox(height: 18),
            TextFormField(
              key: const Key('merchant'),
              controller: _merchant,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Merchant or description',
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter a description' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey(_category),
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items:
                  [
                        'General',
                        'Food',
                        'Transport',
                        'Shopping',
                        'Salary',
                        'Other',
                      ]
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 12),
            if (_kind == TransactionKind.expense)
              OutlinedButton.icon(
                onPressed: _saving ? null : _receipt,
                icon: const Icon(Icons.document_scanner_outlined),
                label: const Text('Review receipt'),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_saving ? 'Saving…' : 'Save transaction'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
