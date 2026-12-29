enum TransactionKind { income, expense }

class Transaction {
  const Transaction({
    required this.merchant,
    required this.amountPaise,
    required this.kind,
    required this.category,
    required this.date,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    merchant: json['merchant'] as String,
    amountPaise: json['amount_paise'] as int,
    kind: TransactionKind.values.byName(json['kind'] as String),
    category: json['category'] as String,
    date: DateTime.parse(json['date'] as String),
  );

  final String merchant;
  final int amountPaise;
  final TransactionKind kind;
  final String category;
  final DateTime date;

  Map<String, Object> toJson() => {
    'merchant': merchant,
    'amount_paise': amountPaise,
    'kind': kind.name,
    'category': category,
    'date': date.toIso8601String().split('T').first,
  };
}

String formatMoney(int paise) {
  final absolute = paise.abs();
  final rupees = (absolute ~/ 100).toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${paise < 0 ? '-' : ''}₹$rupees.${(absolute % 100).toString().padLeft(2, '0')}';
}

int? parseMoney(String input) {
  final match = RegExp(r'^(\d{1,9})(?:\.(\d{1,2}))?$').firstMatch(input.trim());
  if (match == null) return null;
  final amount =
      int.parse(match.group(1)!) * 100 +
      int.parse((match.group(2) ?? '').padRight(2, '0'));
  return amount > 0 ? amount : null;
}
