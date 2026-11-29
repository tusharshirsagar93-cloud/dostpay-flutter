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
  late final TextEditingController _phoneCtrl;
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;

  static const _indianBanks = [
    'State Bank of India (SBI)',
    'HDFC Bank',
    'ICICI Bank',
    'Axis Bank',
    'Kotak Mahindra Bank',
    'Punjab National Bank (PNB)',
    'Bank of Baroda',
    'Canara Bank',
    'Union Bank of India',
    'IndusInd Bank',
    'IDFC First Bank',
    'Yes Bank',
  ];

  static const _russianBanks = [
    'Sberbank (Сбербанк)',
    'T-Bank / Tinkoff (Т-Банк)',
    'VTB Bank (ВТБ)',
    'Alfa-Bank (Альфа-Банк)',
    'Gazprombank (Газпромбанк)',
    'Raiffeisenbank Russia',
    'Sovcombank (Совкомбанк)',
    'Rosselkhozbank (РСХБ)',
    'MTS Bank (МТС Банк)',
    'Ozon Bank (Озон Банк)',
    'Yandex Bank (Яндекс Банк)',
  ];

  @override
  void initState() {
    super.initState();
    _phoneCtrl = TextEditingController(text: ref.read(dostPayProvider).phone);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  String _maskDoc(String doc) {
    if (doc.length <= 4) return '••••';
    return '•••• •••• ${doc.substring(doc.length - 4)}';
  }

  void _openBankSheet(BuildContext context, DostPayNotifier notifier, DostPayState st) {
    String country = st.bankCountry;
    List<String> banks = country == 'Russia' ? _russianBanks : _indianBanks;
    String selectedBank = banks.contains(st.bankName) ? st.bankName : banks.first;
    final accCtrl = TextEditingController(text: st.bankAccount);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          banks = country == 'Russia' ? _russianBanks : _indianBanks;
          if (!banks.contains(selectedBank)) selectedBank = banks.first;
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Link Bank Account', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Switch country to view India or Russia banks', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                const SizedBox(height: 14),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'India', label: Text('🇮🇳 India Banks')),
                    ButtonSegment(value: 'Russia', label: Text('🇷🇺 Russia Banks')),
                  ],
                  selected: {country},
                  onSelectionChanged: (s) => setSheet(() {
                    country = s.first;
                    banks = country == 'Russia' ? _russianBanks : _indianBanks;
                    selectedBank = banks.first;
                  }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedBank,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Select Bank', prefixIcon: Icon(Icons.account_balance_rounded)),
                  items: banks.map((b) => DropdownMenuItem(value: b, child: Text(b, overflow: TextOverflow.ellipsis))).toList(),
                  onChanged: (v) => setSheet(() => selectedBank = v ?? selectedBank),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: accCtrl,
                  decoration: InputDecoration(
                    labelText: country == 'Russia' ? 'SBP Phone / Account Number' : 'Account Number / UPI ID',
                    prefixIcon: const Icon(Icons.numbers_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: () async {
                      await notifier.saveBank(country, selectedBank, accCtrl.text.trim());
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('$selectedBank ($country) saved ✅')),
                        );
                      }
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Bank Details', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openKycSheet(BuildContext context, DostPayNotifier notifier) {
    String docType = 'Passport';
    final docCtrl = TextEditingController();
    final nameCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Passport / Aadhaar KYC', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Saved securely in your Candidate Profile for company verification', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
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
                  onPressed: () async {
                    if (nameCtrl.text.trim().isEmpty || docCtrl.text.trim().length < 5) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter valid Name & Document Number')),
                      );
                      return;
                    }
                    await notifier.completeKyc(
                      fullName: nameCtrl.text.trim(),
                      docType: docType,
                      docNumber: docCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$docType KYC Saved & Verified ✅')),
                      );
                    }
                  },
                  icon: const Icon(Icons.verified_rounded),
                  label: const Text('Submit & Save Profile', style: TextStyle(fontWeight: FontWeight.w700)),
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
        title: Text(state.isLoggedIn ? 'Candidate Profile & KYC' : 'Account & KYC'),
        backgroundColor: Colors.transparent,
        actions: [
          if (state.isLoggedIn)
            TextButton(
              onPressed: () async {
                await notifier.signOut();
                if (context.mounted) Navigator.popUntil(context, (r) => r.isFirst);
              },
              child: const Text('Log Out', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: !state.isLoggedIn
          ? Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: DostPayLogoBadge(size: 72)),
                    const SizedBox(height: 16),
                    const Text(
                      'Sign in to DostPay',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Enter your Russia (+7) or India (+91) mobile number',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Phone Number (+7 / +91)', prefixIcon: Icon(Icons.phone_android_rounded)),
                    ),
                    if (_otpSent) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _otpCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '6-digit OTP Code (use 123456)', prefixIcon: Icon(Icons.lock_outline_rounded)),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 52,
                      child: FilledButton(
                        style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                        onPressed: () async {
                          if (!_otpSent) {
                            setState(() => _otpSent = true);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP sent! Enter 123456 to continue')));
                          } else {
                            await notifier.signIn(_phoneCtrl.text.trim());
                            if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
                          }
                        },
                        child: Text(_otpSent ? 'Verify & Sign In' : 'Send OTP', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
          const Center(child: DostPayLogoBadge(size: 68)),
          const SizedBox(height: 14),
          Text(
            state.isLoggedIn
                ? (state.fullName.isNotEmpty ? state.fullName : 'DostPay Candidate')
                : 'Sign in to DostPay',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            state.isLoggedIn
                ? '${state.phone} • ${state.mode == UserMode.worker ? "Worker" : "Student"} Account'
                : 'Verify your Russia (+7) or India (+91) number & Passport KYC',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 20),
          if (state.isLoggedIn) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Company Compliance Record', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 10),
                    _kv('Full Name', state.fullName.isNotEmpty ? state.fullName : 'Not submitted yet'),
                    _kv('Phone', state.phone),
                    _kv('KYC Document', state.kycVerified ? '${state.kycDocType} (${_maskDoc(state.kycDocNumber)})' : 'Pending'),
                    _kv('Linked Cards', '${state.cards.length} card(s) • Masked for privacy'),
                    _kv('Bank (${state.bankCountry})', state.bankName),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ] else ...[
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
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                style: FilledButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: () async {
                  if (!_otpSent) {
                    setState(() => _otpSent = true);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('OTP sent! Enter 123456 to continue')),
                    );
                  } else {
                    await notifier.signIn(_phoneCtrl.text.trim());
                    if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
                  }
                },
                child: Text(_otpSent ? 'Verify & Sign In' : 'Send OTP', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 18),
          ],
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openKycSheet(context, notifier),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: state.kycVerified ? const Color(0xFF10B981) : Theme.of(context).dividerColor),
              ),
              child: Row(
                children: [
                  Icon(state.kycVerified ? Icons.verified_rounded : Icons.badge_outlined, color: const Color(0xFF10B981)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(state.kycVerified ? 'KYC Verified ✅ (${state.kycDocType})' : 'Passport / Aadhaar KYC', style: const TextStyle(fontWeight: FontWeight.w700)),
                        const Text('Tap to add or update Passport, Aadhaar, or Patent', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _openBankSheet(context, notifier, state),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance_rounded, color: Color(0xFF2563EB)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bank Account (${state.bankCountry})', style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text(state.bankName, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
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

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Text(k, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
            const Spacer(),
            Flexible(child: Text(v, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          ],
        ),
      );
}
