import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';

class LoadInrScreen extends ConsumerStatefulWidget {
  final VoidCallback onDone;
  const LoadInrScreen({super.key, required this.onDone});

  @override
  ConsumerState<LoadInrScreen> createState() => _LoadInrScreenState();
}

class _LoadInrScreenState extends ConsumerState<LoadInrScreen> {
  String _purpose = 'S1301 — Student Living Expenses';
  final _inrCtrl = TextEditingController(text: '10000');

  @override
  void dispose() {
    _inrCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);
    final inr = double.tryParse(_inrCtrl.text.trim()) ?? 0;
    final rate = state.rubToInr > 0 ? state.rubToInr : 1.13;
    final rubAdded = inr / rate;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Load Wallet via Indian UPI', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const Text('RBI LRS compliant instant INR → RUB conversion', style: TextStyle(fontSize: 12.5, color: Color(0xFF8B98B8))),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: _purpose,
          decoration: InputDecoration(
            labelText: 'RBI LRS Purpose Code',
            prefixIcon: Icon(Icons.account_balance_rounded),
          ),
          items: const [
            DropdownMenuItem(value: 'S1301 — Student Living Expenses', child: Text('S1301 — Student Living Expenses')),
            DropdownMenuItem(value: 'S0305 — Family Maintenance', child: Text('S0305 — Family Maintenance')),
            DropdownMenuItem(value: 'S0023 — Travel & Relocation', child: Text('S0023 — Travel & Relocation')),
          ],
          onChanged: (v) => setState(() => _purpose = v ?? _purpose),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _inrCtrl,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Amount (INR ₹)',
            prefixIcon: Icon(Icons.currency_rupee_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: ['5000', '10000', '25000', '50000'].map((amt) {
            return ActionChip(
              label: Text('₹$amt'),
              onPressed: () => setState(() => _inrCtrl.text = amt),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Live Rate: 1 RUB = ₹${rate.toStringAsFixed(4)}', style: const TextStyle(color: Color(0xFF8B98B8), fontSize: 12.5)),
                  const SizedBox(height: 4),
                  const Text('You Receive in Wallet', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                ],
              ),
              const Spacer(),
              Text(
                '₽ ${rubAdded.toStringAsFixed(0)}',
                style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.w800, fontSize: 22),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              if (inr <= 0) return;
              notifier.loadInr(inr, _purpose.split(' ').first);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Credited ₽${rubAdded.toStringAsFixed(0)} from ₹${inr.toStringAsFixed(0)}!')),
              );
              widget.onDone();
            },
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('Pay via Indian UPI', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
