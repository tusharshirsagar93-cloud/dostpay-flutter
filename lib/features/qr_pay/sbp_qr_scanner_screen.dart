import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../core/state/app_state.dart';

class SbpQrScannerScreen extends ConsumerStatefulWidget {
  final VoidCallback onDone;
  const SbpQrScannerScreen({super.key, required this.onDone});

  @override
  ConsumerState<SbpQrScannerScreen> createState() => _SbpQrScannerScreenState();
}

class _SbpQrScannerScreenState extends ConsumerState<SbpQrScannerScreen> {
  final MobileScannerController _scanner = MobileScannerController();
  final _merchantCtrl = TextEditingController(text: 'Pyaterochka Grocery (Moscow)');
  final _amountCtrl = TextEditingController(text: '640');
  String? _scannedRaw;
  bool _torchOn = false;

  @override
  void dispose() {
    _scanner.dispose();
    _merchantCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null || code.isEmpty || code == _scannedRaw) return;
    setState(() {
      _scannedRaw = code;
      final uri = Uri.tryParse(code);
      if (uri != null && uri.host.isNotEmpty) {
        _merchantCtrl.text = uri.queryParameters['merchant'] ??
            uri.queryParameters['pn'] ??
            uri.host;
        final sum = uri.queryParameters['sum'] ?? uri.queryParameters['am'];
        if (sum != null && double.tryParse(sum) != null) {
          _amountCtrl.text = sum;
        }
      } else {
        _merchantCtrl.text = code.length > 42 ? '${code.substring(0, 42)}...' : code;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Scan Russian SBP QR',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'Point camera at any SBP / Universal QR',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF8B98B8)),
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              onPressed: () {
                _scanner.toggleTorch();
                setState(() => _torchOn = !_torchOn);
              },
              icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            ),
            const SizedBox(width: 6),
            IconButton.filledTonal(
              onPressed: () => _scanner.switchCamera(),
              icon: const Icon(Icons.cameraswitch_rounded),
            ),
          ],
        ),
        const SizedBox(height: 14),

        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 250,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              border: Border.all(
                color: _scannedRaw != null
                    ? const Color(0xFF10B981)
                    : Theme.of(context).colorScheme.primary,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _scanner,
                  onDetect: _onDetect,
                ),
                Center(
                  child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _scannedRaw != null
                            ? const Color(0xFF10B981)
                            : Colors.white.withOpacity(0.85),
                        width: 2.5,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                if (_scannedRaw != null)
                  Positioned(
                    bottom: 10,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'QR Detected ✅ Ready to pay',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        TextField(
          controller: _merchantCtrl,
          decoration: InputDecoration(
            labelText: 'Merchant / QR Payload',
            prefixIcon: Icon(Icons.storefront_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Amount (RUB ₽)',
            prefixIcon: const Icon(Icons.currency_ruble_rounded),
            helperText: 'Available: ₽${state.rubBalance.toStringAsFixed(0)} • 1 RUB = ₹${state.rubToInr.toStringAsFixed(3)}',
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
              final amt = double.tryParse(_amountCtrl.text.trim()) ?? 0;
              final ok = notifier.payQr(_merchantCtrl.text.trim(), amt);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Paid ₽${amt.toStringAsFixed(0)} via SBP Instant!'
                        : 'Card frozen or insufficient balance',
                  ),
                ),
              );
              if (ok) widget.onDone();
            },
            icon: const Icon(Icons.bolt_rounded),
            label: const Text(
              'Pay via SBP Instant',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
