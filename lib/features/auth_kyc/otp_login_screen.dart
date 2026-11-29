import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';
import '../wallet/home_dashboard_screen.dart';

class OtpLoginScreen extends ConsumerStatefulWidget {
  const OtpLoginScreen({super.key});

  @override
  ConsumerState<OtpLoginScreen> createState() => _OtpLoginScreenState();
}

class _OtpLoginScreenState extends ConsumerState<OtpLoginScreen> {
  final _phoneCtrl = TextEditingController(text: '+7 999 412 8810');
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _openKycSheet(BuildContext context, DostPayNotifier notifier) {
    String docType = 'Passport';
    final docCtrl = TextEditingController();
    final nameCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Passport / Aadhaar KYC', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Unlock higher RBI LRS & Russian SBP limits', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: docType,
                decoration: const InputDecoration(labelText: 'Document Type', prefixIcon: Icon(Icons.badge_outlined)),
                items: const [
                  DropdownMenuItem(value: 'Passport', child: Text('International Passport')),
                  DropdownMenuItem(value: 'Aadhaar', child: Text('Indian Aadhaar Card')),
                  DropdownMenuItem(value: 'Russian Patent', child: Text('Russian Work Patent / Visa')),
                ],
                onChanged: (v) => setSheet(() => docType = v ?? 'Passport'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name (as on document)', prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: docCtrl,
                decoration: InputDecoration(labelText: '$docType Number', prefixIcon: const Icon(Icons.numbers_rounded)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: () {
                    if (nameCtrl.text.trim().isEmpty || docCtrl.text.trim().length < 5) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter valid Name & Document Number')),
                      );
                      return;
                    }
                    notifier.completeKyc();
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('$docType KYC Verified ✅')),
                    );
                  },
                  icon: const Icon(Icons.verified_rounded),
                  label: const Text('Submit & Verify KYC', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account & KYC'),
        backgroundColor: Colors.transparent,
        actions: [
          if (state.isLoggedIn)
            TextButton(
              onPressed: () {
                notifier.signOut();
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              child: const Text('Log Out', style: TextStyle(color: Colors.redAccent)),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: DostPayLogoBadge(size: 68)),
          const SizedBox(height: 16),
          const Text(
            'Sign in to DostPay',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Verify your Russia (+7) or India (+91) number & Passport KYC',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number (+7 / +91)',
              prefixIcon: Icon(Icons.phone_android_rounded),
            ),
          ),
          if (_otpSent) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _otpCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: '6-digit OTP Code (use 123456)',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                if (!_otpSent) {
                  setState(() => _otpSent = true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('OTP sent! Enter 123456 to continue')),
                  );
                } else {
                  notifier.signIn();
                  if (Navigator.canPop(context)) Navigator.pop(context);
                }
              },
              child: Text(
                _otpSent ? 'Verify & Sign In' : 'Send OTP',
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 22),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openKycSheet(context, notifier),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: state.kycVerified ? const Color(0xFF10B981) : Theme.of(context).dividerColor,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    state.kycVerified ? Icons.verified_rounded : Icons.badge_outlined,
                    color: const Color(0xFF10B981),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.kycVerified ? 'KYC Verified ✅' : 'Passport / Aadhaar KYC',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Text(
                          'Tap to upload Passport, Aadhaar, or Patent details',
                          style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
