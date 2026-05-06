import 'transaction_model.dart';

class WalletModel {
  final int balance;
  final String balanceHours;
  final double totalHoursTaught;
  final double totalHoursLearned;
  final List<TransactionModel> transactions;

  WalletModel({
    required this.balance,
    required this.balanceHours,
    required this.totalHoursTaught,
    required this.totalHoursLearned,
    required this.transactions,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      balance: json['balance'] as int? ?? 0,
      balanceHours: json['balanceHours']?.toString() ?? '0.0',
      totalHoursTaught: (json['totalHoursTaught'] as num?)?.toDouble() ?? 0.0,
      totalHoursLearned: (json['totalHoursLearned'] as num?)?.toDouble() ?? 0.0,
      transactions: (json['transactions'] as List? ?? [])
          .map((t) => TransactionModel.fromJson(t))
          .toList(),
    );
  }
}
