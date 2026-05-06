import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:swaptime_app/modules/wallet/wallet_controller.dart';
import '../../data/models/transaction_model.dart';
import '../../theme/app_theme.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.put(WalletController());

    return Scaffold(
      appBar: AppBar(title: const Text('Time Wallet')),
      body: Obx(() {
        if (ctrl.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: AppTheme.primary));
        }
        final wallet = ctrl.walletData.value;
        if (wallet == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    color: AppTheme.error, size: 48),
                const SizedBox(height: 16),
                const Text('Failed to load wallet data',
                    style: TextStyle(color: AppTheme.textMuted)),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: ctrl.load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: ctrl.load,
          color: AppTheme.primary,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Balance card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2A2A00), AppTheme.darkCard],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Available Balance',
                        style:
                            TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(wallet.balanceHours,
                            style: const TextStyle(
                                color: AppTheme.primary,
                                fontSize: 48,
                                fontWeight: FontWeight.w900)),
                        const Padding(
                          padding: EdgeInsets.only(bottom: 10, left: 6),
                          child: Text('hours',
                              style: TextStyle(
                                  color: AppTheme.primary, fontSize: 18)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _StatItem(
                          icon: Icons.school_outlined,
                          label: 'Taught',
                          value:
                              '${wallet.totalHoursTaught.toStringAsFixed(1)}h',
                        ),
                        const SizedBox(width: 24),
                        _StatItem(
                          icon: Icons.menu_book_outlined,
                          label: 'Learned',
                          value:
                              '${wallet.totalHoursLearned.toStringAsFixed(1)}h',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
              const Text('Transaction History',
                  style: TextStyle(
                      color: AppTheme.textLight,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (wallet.transactions.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Icon(Icons.receipt_long,
                            color: AppTheme.textMuted, size: 48),
                        const SizedBox(height: 12),
                        Text('No transactions yet',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: AppTheme.textMuted)),
                      ],
                    ),
                  ),
                )
              else
                ...wallet.transactions
                    .map((t) => _TransactionTile(tx: t))
                    .toList(),

              const SizedBox(height: 20),
            ],
          ),
        );
      }),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textMuted, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            Text(value,
                style: const TextStyle(
                    color: AppTheme.textLight, fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final TransactionModel tx;

  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isCredit = tx.isCredit;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isCredit ? AppTheme.success : AppTheme.error)
                  .withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isCredit ? Icons.add : Icons.remove,
              color: isCredit ? AppTheme.success : AppTheme.error,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.reason,
                    style: const TextStyle(
                        color: AppTheme.textLight, fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(DateFormat('MMM d, yyyy · HH:mm').format(tx.createdAt),
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isCredit ? '+' : '-'}${(tx.amount / 60).toStringAsFixed(1)}h',
            style: TextStyle(
              color: isCredit ? AppTheme.success : AppTheme.error,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
