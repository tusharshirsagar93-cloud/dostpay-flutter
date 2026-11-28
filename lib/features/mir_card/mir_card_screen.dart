import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';

class MirCardScreen extends ConsumerStatefulWidget {
  const MirCardScreen({super.key});

  @override
  ConsumerState<MirCardScreen> createState() => _MirCardScreenState();
}

class _MirCardScreenState extends ConsumerState<MirCardScreen> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Mir Virtual Card', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const Text('Tap & Pay across Russia + online subscriptions', style: TextStyle(fontSize: 12.5, color: Color(0xFF8B98B8))),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: state.cardFrozen
                  ? [const Color(0xFF334155), const Color(0xFF1E293B)]
                  : [const Color(0xFF4338CA), const Color(0xFF1E1B4B)],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.16)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('DOSTPAY VIRTUAL', style: TextStyle(fontSize: 12, letterSpacing: 1.4, color: Color(0xFFC7D2FE))),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      state.cardFrozen ? 'FROZEN' : 'MIR',
                      style: TextStyle(
                        color: state.cardFrozen ? Colors.amber : const Color(0xFF34D399),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.amber.shade300,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Icon(Icons.wifi_rounded, color: Colors.white70),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                _showDetails ? '2200 7014 8821 4829' : '2200 •••• •••• 4829',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 2),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text('AARAV SHARMA • 11/29', style: TextStyle(color: Color(0xFFC7D2FE), fontSize: 12.5)),
                  const Spacer(),
                  Text(_showDetails ? 'CVV 842' : 'CVV •••', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _showDetails = !_showDetails),
                icon: Icon(_showDetails ? Icons.visibility_off : Icons.visibility),
                label: Text(_showDetails ? 'Hide Details' : 'Show Card'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Clipboard.setData(const ClipboardData(text: '2200701488214829'));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Card number copied!')),
                  );
                },
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Copy Number'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: SwitchListTile(
            title: const Text('NFC Tap & Pay (Android)', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Contactless Mir Pay terminals', style: TextStyle(fontSize: 12, color: Color(0xFF8B98B8))),
            value: state.nfcEnabled,
            onChanged: (_) => notifier.toggleNfc(),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: SwitchListTile(
            title: const Text('Freeze Virtual Card', style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text('Temporarily block all QR & card spends', style: TextStyle(fontSize: 12, color: Color(0xFF8B98B8))),
            value: state.cardFrozen,
            onChanged: (_) => notifier.toggleFreeze(),
          ),
        ),
      ],
    );
  }
}
