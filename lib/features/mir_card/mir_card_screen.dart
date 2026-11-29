import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';

class MirCardScreen extends ConsumerStatefulWidget {
  const MirCardScreen({super.key});

  @override
  ConsumerState<MirCardScreen> createState() => _MirCardScreenState();
}

class _MirCardScreenState extends ConsumerState<MirCardScreen> {
  bool _headUnlocked = false;

  String _formatNum(String num, bool show) {
    final padded = num.padRight(16, '0').substring(0, 16);
    if (show) {
      return '${padded.substring(0, 4)} ${padded.substring(4, 8)} ${padded.substring(8, 12)} ${padded.substring(12, 16)}';
    }
    return '•••• •••• •••• ${padded.substring(12, 16)}';
  }

  void _openHeadAccessDialog(BuildContext context) {
    if (_headUnlocked) {
      setState(() => _headUnlocked = false);
      return;
    }
    final pinCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Authorized Head Access'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Full card details & CVV are restricted to Authorized Company Head only.', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            const SizedBox(height: 12),
            TextField(
              controller: pinCtrl,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Head Access PIN (2026)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (pinCtrl.text.trim() == '2026') {
                setState(() => _headUnlocked = true);
                Navigator.pop(ctx);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid Head PIN')));
              }
            },
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
  }

  void _openAddCardSheet(BuildContext context, DostPayNotifier notifier) {
    final holderCtrl = TextEditingController();
    final numCtrl = TextEditingController(text: '2200 ');
    final expCtrl = TextEditingController(text: '12/29');
    final cvvCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Mir / Bank Card', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Stored masked (•••• last 4 digits) for candidate privacy', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
            const SizedBox(height: 16),
            TextField(
              controller: holderCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Card Holder Name', prefixIcon: Icon(Icons.person_outline)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: numCtrl,
              keyboardType: TextInputType.number,
              maxLength: 19,
              decoration: const InputDecoration(labelText: '16-Digit Card Number (Mir starts 2200)', prefixIcon: Icon(Icons.credit_card), counterText: ''),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: expCtrl,
                    keyboardType: TextInputType.datetime,
                    decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: cvvCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'CVV', counterText: ''),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: () async {
                  final digits = numCtrl.text.replaceAll(RegExp(r'\D'), '');
                  if (holderCtrl.text.trim().isEmpty || digits.length < 16 || cvvCtrl.text.trim().length < 3) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid Name, 16-digit card number & CVV')));
                    return;
                  }
                  await notifier.addCard(holderCtrl.text.trim(), digits, expCtrl.text.trim(), cvvCtrl.text.trim());
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Card linked & masked securely 🔒')));
                  }
                },
                icon: const Icon(Icons.add_card_rounded),
                label: const Text('Save & Link Card', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);
    final card = state.cards[state.activeCardIndex.clamp(0, state.cards.length - 1)];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Mir & Bank Cards', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  Text('Masked for privacy • Head access only', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                ],
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _openAddCardSheet(context, notifier),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Card'),
            ),
          ],
        ),
        if (state.cards.length > 1) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.cards.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = state.cards[i];
                final active = i == state.activeCardIndex;
                return ChoiceChip(
                  label: Text('${c.brand} •••• ${c.number.substring(c.number.length - 4)}'),
                  selected: active,
                  onSelected: (_) => notifier.selectCard(i),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: state.cardFrozen
                  ? [const Color(0xFF334155), const Color(0xFF1E293B)]
                  : [const Color(0xFF2563EB), const Color(0xFF1E1B4B)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('DOSTPAY CARD', style: TextStyle(fontSize: 12, letterSpacing: 1.4, color: Color(0xFFDBEAFE))),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF10B981).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      state.cardFrozen ? 'FROZEN' : card.brand,
                      style: TextStyle(color: state.cardFrozen ? Colors.amber : const Color(0xFF34D399), fontWeight: FontWeight.w800, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(width: 40, height: 28, decoration: BoxDecoration(color: Colors.amber.shade300, borderRadius: BorderRadius.circular(6))),
                  const SizedBox(width: 12),
                  const Icon(Icons.wifi_rounded, color: Colors.white70),
                ],
              ),
              const SizedBox(height: 18),
              Text(_formatNum(card.number, _headUnlocked), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: 1.8, color: Colors.white)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('${card.holder} • ${card.expiry}', style: const TextStyle(color: Color(0xFFDBEAFE), fontSize: 12.5)),
                  const Spacer(),
                  Text(_headUnlocked ? 'CVV ${card.cvv}' : 'CVV •••', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _openHeadAccessDialog(context),
            icon: Icon(_headUnlocked ? Icons.lock_open_rounded : Icons.admin_panel_settings_rounded),
            label: Text(_headUnlocked ? 'Lock Full Card Details' : '🔒 Head Access Only (View Full Card)'),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: const Text('NFC Tap & Pay (Android)', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Contactless Mir Pay terminals', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            value: state.nfcEnabled,
            onChanged: (_) => notifier.toggleNfc(),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Freeze Virtual Card', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Temporarily block all QR & card spends', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            value: state.cardFrozen,
            onChanged: (_) => notifier.toggleFreeze(),
          ),
        ),
      ],
    );
  }
}
