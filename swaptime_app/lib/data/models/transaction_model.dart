import 'session_model.dart';

class TransactionModel {
  final int id;
  final String type;
  final int amount;
  final String reason;
  final int balanceAfter;
  final DateTime createdAt;
  final SessionModel? session;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.reason,
    required this.balanceAfter,
    required this.createdAt,
    this.session,
  });

  bool get isCredit => type == 'credit';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    return TransactionModel(
      id: parseInt(json['id']),
      type: json['type']?.toString() ?? 'credit',
      amount: parseInt(json['amount']),
      reason: json['reason']?.toString() ?? '',
      balanceAfter: parseInt(json['balanceAfter']),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      session: json['Session'] != null
          ? SessionModel.fromJson(json['Session'])
          : null,
    );
  }
}

class WalletData {
  final int balance;
  final String balanceHours;
  final double totalHoursTaught;
  final double totalHoursLearned;
  final List<TransactionModel> transactions;

  WalletData({
    required this.balance,
    required this.balanceHours,
    required this.totalHoursTaught,
    required this.totalHoursLearned,
    required this.transactions,
  });

  factory WalletData.fromJson(Map<String, dynamic> json) => WalletData(
        balance: json['balance'] as int? ?? 0,
        balanceHours: json['balanceHours']?.toString() ?? '0.0',
        totalHoursTaught: (json['totalHoursTaught'] as num?)?.toDouble() ?? 0.0,
        totalHoursLearned:
            (json['totalHoursLearned'] as num?)?.toDouble() ?? 0.0,
        transactions: (json['transactions'] as List? ?? [])
            .map((t) => TransactionModel.fromJson(t))
            .toList(),
      );
}
