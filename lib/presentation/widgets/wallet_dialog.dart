import 'package:flutter/material.dart';
import '../../app.dart';
import '../../core/utils/money.dart';

class WalletDialog extends StatefulWidget {
  const WalletDialog({super.key});

  static Future<void> show(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const WalletDialog(),
    );
  }

  @override
  State<WalletDialog> createState() => _WalletDialogState();
}

class _WalletDialogState extends State<WalletDialog> {
  final amountController = TextEditingController();
  bool isDeposit = true;
  String? error;

  @override
  void dispose() {
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.account_balance_wallet_outlined, size: 28),
              const SizedBox(width: 10),
              const Text(
                'Wallet & Funds',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withOpacity(0.35),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Available Cash', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    Text(
                      Money.formatPaise(controller.balancePaise),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const Icon(Icons.account_balance, size: 32, color: Colors.indigo),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Add Funds')),
              ButtonSegment(value: false, label: Text('Withdraw')),
            ],
            selected: {isDeposit},
            onSelectionChanged: (val) => setState(() {
              isDeposit = val.first;
              error = null;
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount (in ₹)',
              hintText: 'e.g. 50000',
              prefixText: '₹ ',
              errorText: error,
            ),
            onChanged: (_) => setState(() => error = null),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [10000, 50000, 100000, 500000].map((rupees) {
              return ActionChip(
                label: Text('+₹${Money.formatDouble(rupees.toDouble()).replaceAll('.00', '')}'),
                onPressed: () {
                  amountController.text = rupees.toString();
                  setState(() => error = null);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: () async {
                final rupees = double.tryParse(amountController.text.trim());
                if (rupees == null || rupees <= 0) {
                  setState(() => error = 'Enter a valid amount in rupees.');
                  return;
                }

                final paise = (rupees * 100).round();
                if (isDeposit) {
                  await controller.depositFunds(paise);
                  if (mounted) Navigator.pop(context);
                } else {
                  final err = await controller.withdrawFunds(paise);
                  if (mounted) {
                    if (err != null) {
                      setState(() => error = err);
                    } else {
                      Navigator.pop(context);
                    }
                  }
                }
              },
              child: Text(isDeposit ? 'Deposit Funds' : 'Withdraw Funds'),
            ),
          ),
        ],
      ),
    );
  }
}
