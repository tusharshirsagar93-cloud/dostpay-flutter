import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';

class SendHomeScreen extends ConsumerStatefulWidget {
  final VoidCallback onDone;
  const SendHomeScreen({super.key, required this.onDone});

  @override
  ConsumerState<SendHomeScreen> createState() => _SendHomeScreenState();
}

class _SendHomeScreenState extends ConsumerState<SendHomeScreen> {
  String _currency = 'INR';
  final _rubCtrl = TextEditingController(text: '15000');
  final _toCtrl = TextEditingController(text: 'maa.sharma@okicici');

  @override
  void dispose() {
    _rubCtrl.dispose();
    _toCtrl.dispose();
    super.dispose();
  }

  double _rateFor(DostPayState s) {
    switch (_currency) {
      case 'BDT':
        return s.rubToBdt;
      case 'PKR':
        return s.rubToPkr;
      case 'NPR':
        return s.rubToNpr;
      default:
        return s.rubToInr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);
    final rate = _rateFor(state);
    final rubAmt = double.tryParse(_rubCtrl.text.trim()) ?? 0;
    final isPro = state.plan == PlanTier.pro;
    final fxFee = rubAmt * (isPro ? 0.001 : 0.008);
    final flatFee = isPro ? 50.0 : 120.0;
    final netRub = (rubAmt - fxFee - flatFee).clamp(0.0, double.infinity);
    final payout = netRub * rate;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Send Money Home', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  Text('Instant UPI / bKash / Easypaisa payout', style: TextStyle(fontSize: 12.5, color: Color(0xFF8B98B8))),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: state.isRateLoading ? null : () => notifier.fetchLiveRates(),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Row(
            children: [
              _tierBtn('Free (0.8% + ₽120)', !isPro, () => notifier.togglePlan(PlanTier.free)),
              _tierBtn('Pro (0.1% + ₽50)', isPro, () => notifier.togglePlan(PlanTier.pro)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          value: _currency,
          decoration: InputDecoration(
            labelText: 'Destination Currency (Live Rate)',
            prefixIcon: Icon(Icons.public_rounded),
          ),
          items: [
            DropdownMenuItem(value: 'INR', child: Text('INR — India (1 RUB = ₹${state.rubToInr.toStringAsFixed(4)})')),
            DropdownMenuItem(value: 'BDT', child: Text('BDT — Bangladesh (1 RUB = ৳${state.rubToBdt.toStringAsFixed(3)})')),
            DropdownMenuItem(value: 'PKR', child: Text('PKR — Pakistan (1 RUB = ₨${state.rubToPkr.toStringAsFixed(3)})')),
            DropdownMenuItem(value: 'NPR', child: Text('NPR — Nepal (1 RUB = ₨${state.rubToNpr.toStringAsFixed(3)})')),
          ],
          onChanged: (v) => setState(() => _currency = v ?? 'INR'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _rubCtrl,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'You Send (RUB ₽)',
            prefixIcon: const Icon(Icons.currency_ruble_rounded),
            helperText: 'Available: ₽${state.rubBalance.toStringAsFixed(0)}',
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _toCtrl,
          decoration: InputDecoration(
            labelText: 'Recipient UPI / bKash / Bank ID',
            prefixIcon: Icon(Icons.person_pin_rounded),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          child: Column(
            children: [
              _row('Live Rate (${state.rateUpdatedAt})', '1 RUB = ${rate.toStringAsFixed(4)} $_currency'),
              const SizedBox(height: 6),
              _row('FX Margin', '₽ ${fxFee.toStringAsFixed(0)}'),
              const SizedBox(height: 6),
              _row('Flat Fee', '₽ ${flatFee.toStringAsFixed(0)}'),
              const SizedBox(height: 6),
              _row('Net Rubles Converted', '₽ ${netRub.toStringAsFixed(0)}'),
              Divider(height: 20, color: Color(0xFF232E4D)),
              Row(
                children: [
                  const Text('Family Receives', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const Spacer(),
                  Text(
                    '${payout.toStringAsFixed(0)} $_currency (₽${netRub.toStringAsFixed(0)})',
                    style: const TextStyle(color: Color(0xFF34D399), fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                ],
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
              final ok = notifier.sendHome(_toCtrl.text.trim(), _currency, rubAmt, payout);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(ok ? 'Sent ${payout.toStringAsFixed(0)} $_currency!' : 'Min ₽200 or insufficient balance')),
              );
              if (ok) widget.onDone();
            },
            icon: const Icon(Icons.send_rounded),
            label: const Text('Send Money Home Now', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _tierBtn(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF10B981) : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.black : const Color(0xFF8B98B8),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Row(
        children: [
          Text(k, style: const TextStyle(color: Color(0xFF8B98B8), fontSize: 13)),
          const Spacer(),
          Text(v, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      );
}
