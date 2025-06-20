import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2425_g01/providers/balance_provider.dart';

class BalancePage extends ConsumerWidget {
  final int tricountId;

  const BalancePage({super.key, required this.tricountId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final balancesAsync = ref.watch(balanceProvider(tricountId));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.primary,
        title: Text("Balance", style: TextStyle(color: colorScheme.onPrimary)),
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.refresh(balanceProvider(tricountId));
            },
          ),
        ],
      ),
      body: balancesAsync.when(
        data: (balances) {
          balances.sort((a, b) => a.fullName.compareTo(b.fullName));
          final maxAbs = balances.isEmpty
              ? 0.0
              : balances.map((e) => e.balance.abs()).reduce((a, b) => a > b ? a : b);

          return ListView.builder(
            itemCount: balances.length,
            itemBuilder: (context, index) {
              final b = balances[index];
              final isPositive = b.balance > 0;
              final isNegative = b.balance < 0;
              final isZero = b.balance == 0;

              final widthFactor = maxAbs == 0
                  ? 0.0
                  : (b.balance.abs() / maxAbs) * 0.5;
              final barWidth = MediaQuery.of(context).size.width * widthFactor;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: isNegative
                            ? _buildColoredBalance(b.balance, barWidth, Colors.red.shade300)
                            : isPositive
                            ? Text(
                          b.fullName,
                          style: const TextStyle(fontSize: 16),
                        )
                            : Text(
                          b.fullName,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: isNegative
                            ? Text(
                          b.fullName,
                          style: const TextStyle(fontSize: 16),
                        )
                            : isPositive
                            ? _buildColoredBalance(b.balance, barWidth, Colors.green.shade400)
                            : const Text(
                          "0.00 €",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Erreur : $err")),
      ),
    );
  }

  Widget _buildColoredBalance(double balance, double width, Color color) {
    final safeWidth = width.clamp(60.0, 150.0); // maxWidth facultatif ici

    return Container(
      width: safeWidth,
      height: 32,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        "${balance.toStringAsFixed(2)} €",
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 14, // ou 16 selon ton UI
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
