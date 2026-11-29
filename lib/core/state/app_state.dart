import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum UserMode { worker, student }
enum PlanTier { free, plus, pro }

class LinkedCard {
  final String id;
  final String brand;
  final String holder;
  final String number;
  final String expiry;
  final String cvv;

  const LinkedCard({
    required this.id,
    required this.brand,
    required this.holder,
    required this.number,
    required this.expiry,
    required this.cvv,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'brand': brand,
        'holder': holder,
        'number': number,
        'expiry': expiry,
        'cvv': cvv,
      };

  factory LinkedCard.fromJson(Map<String, dynamic> m) => LinkedCard(
        id: m['id'] ?? '',
        brand: m['brand'] ?? 'MIR',
        holder: m['holder'] ?? '',
        number: m['number'] ?? '',
        expiry: m['expiry'] ?? '',
        cvv: m['cvv'] ?? '',
      );
}

class TxItem {
  final String title;
  final String subtitle;
  final double rubAmount;
  final String time;

  const TxItem({
    required this.title,
    required this.subtitle,
    required this.rubAmount,
    required this.time,
  });
}

class DostPayState {
  final bool isReady;
  final UserMode mode;
  final PlanTier plan;
  final double rubBalance;
  final bool cardFrozen;
  final bool nfcEnabled;
  final double rubToInr;
  final double rubToUsd;
  final double rubToBdt;
  final double rubToPkr;
  final double rubToNpr;
  final bool isRateLoading;
  final bool isLiveRate;
  final bool isDarkMode;
  final bool isLoggedIn;
  final bool kycVerified;
  final String phone;
  final String fullName;
  final String kycDocType;
  final String kycDocNumber;
  final String bankCountry;
  final String bankName;
  final String bankAccount;
  final String rateUpdatedAt;
  final List<LinkedCard> cards;
  final int activeCardIndex;
  final List<TxItem> transactions;

  const DostPayState({
    this.isReady = false,
    this.mode = UserMode.worker,
    this.plan = PlanTier.free,
    this.rubBalance = 48500.0,
    this.cardFrozen = false,
    this.nfcEnabled = true,
    this.rubToInr = 1.13,
    this.rubToUsd = 0.011,
    this.rubToBdt = 1.32,
    this.rubToPkr = 3.05,
    this.rubToNpr = 1.81,
    this.isRateLoading = false,
    this.isLiveRate = false,
    this.isDarkMode = false,
    this.isLoggedIn = false,
    this.kycVerified = false,
    this.phone = '+7 999 412 8810',
    this.fullName = '',
    this.kycDocType = '',
    this.kycDocNumber = '',
    this.bankCountry = 'India',
    this.bankName = 'State Bank of India (SBI)',
    this.bankAccount = '',
    this.rateUpdatedAt = 'Cached',
    this.cards = const [
      LinkedCard(
        id: 'c1',
        brand: 'MIR',
        holder: 'AARAV SHARMA',
        number: '2200701488214829',
        expiry: '11/29',
        cvv: '842',
      ),
    ],
    this.activeCardIndex = 0,
    this.transactions = const [
      TxItem(
        title: 'Pyaterochka Grocery',
        subtitle: 'SBP Universal QR • Moscow',
        rubAmount: -840,
        time: 'Today, 6:15 PM',
      ),
      TxItem(
        title: 'Sent to Maa (India UPI)',
        subtitle: 'Instant IMPS • INR',
        rubAmount: -20120,
        time: 'Yesterday',
      ),
      TxItem(
        title: 'Salary Credit (Rubles)',
        subtitle: 'Employer Payroll • MIR Bank',
        rubAmount: 65000,
        time: '20 Nov',
      ),
    ],
  });

  DostPayState copyWith({
    bool? isReady,
    UserMode? mode,
    PlanTier? plan,
    double? rubBalance,
    bool? cardFrozen,
    bool? nfcEnabled,
    double? rubToInr,
    double? rubToUsd,
    double? rubToBdt,
    double? rubToPkr,
    double? rubToNpr,
    bool? isRateLoading,
    bool? isLiveRate,
    bool? isDarkMode,
    bool? isLoggedIn,
    bool? kycVerified,
    String? phone,
    String? fullName,
    String? kycDocType,
    String? kycDocNumber,
    String? bankCountry,
    String? bankName,
    String? bankAccount,
    String? rateUpdatedAt,
    List<LinkedCard>? cards,
    int? activeCardIndex,
    List<TxItem>? transactions,
  }) {
    return DostPayState(
      isReady: isReady ?? this.isReady,
      mode: mode ?? this.mode,
      plan: plan ?? this.plan,
      rubBalance: rubBalance ?? this.rubBalance,
      cardFrozen: cardFrozen ?? this.cardFrozen,
      nfcEnabled: nfcEnabled ?? this.nfcEnabled,
      rubToInr: rubToInr ?? this.rubToInr,
      rubToUsd: rubToUsd ?? this.rubToUsd,
      rubToBdt: rubToBdt ?? this.rubToBdt,
      rubToPkr: rubToPkr ?? this.rubToPkr,
      rubToNpr: rubToNpr ?? this.rubToNpr,
      isRateLoading: isRateLoading ?? this.isRateLoading,
      isLiveRate: isLiveRate ?? this.isLiveRate,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      kycVerified: kycVerified ?? this.kycVerified,
      phone: phone ?? this.phone,
      fullName: fullName ?? this.fullName,
      kycDocType: kycDocType ?? this.kycDocType,
      kycDocNumber: kycDocNumber ?? this.kycDocNumber,
      bankCountry: bankCountry ?? this.bankCountry,
      bankName: bankName ?? this.bankName,
      bankAccount: bankAccount ?? this.bankAccount,
      rateUpdatedAt: rateUpdatedAt ?? this.rateUpdatedAt,
      cards: cards ?? this.cards,
      activeCardIndex: activeCardIndex ?? this.activeCardIndex,
      transactions: transactions ?? this.transactions,
    );
  }
}

class DostPayNotifier extends StateNotifier<DostPayState> {
  DostPayNotifier() : super(const DostPayState()) {
    _loadSavedState();
    fetchLiveRates();
  }

  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 7),
      receiveTimeout: const Duration(seconds: 7),
    ),
  );

  Future<void> _loadSavedState() async {
    try {
      final logged = await _storage.read(key: 'dp_logged_in') == 'true';
      final kyc = await _storage.read(key: 'dp_kyc_verified') == 'true';
      final phone = await _storage.read(key: 'dp_phone');
      final name = await _storage.read(key: 'dp_full_name');
      final docType = await _storage.read(key: 'dp_kyc_type');
      final docNum = await _storage.read(key: 'dp_kyc_num');
      final bCountry = await _storage.read(key: 'dp_bank_country');
      final bName = await _storage.read(key: 'dp_bank_name');
      final bAcc = await _storage.read(key: 'dp_bank_acc');
      final cardsJson = await _storage.read(key: 'dp_cards');
      List<LinkedCard>? savedCards;
      if (cardsJson != null && cardsJson.isNotEmpty) {
        final decoded = jsonDecode(cardsJson) as List<dynamic>;
        savedCards = decoded
            .map((e) => LinkedCard.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      state = state.copyWith(
        isReady: true,
        isLoggedIn: logged,
        kycVerified: kyc,
        phone: phone ?? state.phone,
        fullName: name ?? state.fullName,
        kycDocType: docType ?? state.kycDocType,
        kycDocNumber: docNum ?? state.kycDocNumber,
        bankCountry: bCountry ?? state.bankCountry,
        bankName: bName ?? state.bankName,
        bankAccount: bAcc ?? state.bankAccount,
        cards: (savedCards != null && savedCards.isNotEmpty) ? savedCards : null,
      );
    } catch (_) {
      state = state.copyWith(isReady: true);
    }
  }

  Future<void> fetchLiveRates() async {
    state = state.copyWith(isRateLoading: true);
    try {
      final res = await _dio.get('https://open.er-api.com/v6/latest/RUB');
      final rates = res.data?['rates'] as Map<String, dynamic>?;
      if (rates != null && rates['INR'] != null) {
        final now = DateTime.now();
        final hh = now.hour.toString().padLeft(2, '0');
        final mm = now.minute.toString().padLeft(2, '0');
        state = state.copyWith(
          rubToInr: (rates['INR'] as num).toDouble(),
          rubToUsd: (rates['USD'] as num?)?.toDouble() ?? state.rubToUsd,
          rubToBdt: (rates['BDT'] as num?)?.toDouble() ?? state.rubToBdt,
          rubToPkr: (rates['PKR'] as num?)?.toDouble() ?? state.rubToPkr,
          rubToNpr: (rates['NPR'] as num?)?.toDouble() ?? state.rubToNpr,
          isRateLoading: false,
          isLiveRate: true,
          rateUpdatedAt: '$hh:$mm',
        );
        return;
      }
    } catch (_) {}
    state = state.copyWith(isRateLoading: false);
  }

  void toggleMode(UserMode mode) => state = state.copyWith(mode: mode);
  void togglePlan(PlanTier plan) => state = state.copyWith(plan: plan);
  void toggleFreeze() => state = state.copyWith(cardFrozen: !state.cardFrozen);
  void toggleNfc() => state = state.copyWith(nfcEnabled: !state.nfcEnabled);
  void toggleTheme() => state = state.copyWith(isDarkMode: !state.isDarkMode);
  void selectCard(int idx) => state = state.copyWith(activeCardIndex: idx);

  Future<void> signIn(String phone) async {
    state = state.copyWith(isLoggedIn: true, phone: phone);
    await _storage.write(key: 'dp_logged_in', value: 'true');
    await _storage.write(key: 'dp_phone', value: phone);
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoggedIn: false);
    await _storage.write(key: 'dp_logged_in', value: 'false');
  }

  Future<void> saveBank(String country, String bank, String acc) async {
    state = state.copyWith(bankCountry: country, bankName: bank, bankAccount: acc);
    await _storage.write(key: 'dp_bank_country', value: country);
    await _storage.write(key: 'dp_bank_name', value: bank);
    await _storage.write(key: 'dp_bank_acc', value: acc);
  }

  Future<void> completeKyc({
    required String fullName,
    required String docType,
    required String docNumber,
  }) async {
    state = state.copyWith(
      kycVerified: true,
      fullName: fullName,
      kycDocType: docType,
      kycDocNumber: docNumber,
    );
    await _storage.write(key: 'dp_kyc_verified', value: 'true');
    await _storage.write(key: 'dp_full_name', value: fullName);
    await _storage.write(key: 'dp_kyc_type', value: docType);
    await _storage.write(key: 'dp_kyc_num', value: docNumber);
  }

  Future<void> addCard(String holder, String rawNumber, String expiry, String cvv) async {
    final numClean = rawNumber.replaceAll(RegExp(r'\D'), '');
    final brand = numClean.startsWith('22')
        ? 'MIR'
        : numClean.startsWith('4')
            ? 'VISA'
            : numClean.startsWith('5')
                ? 'MASTERCARD'
                : 'RUPAY';
    final next = [
      ...state.cards,
      LinkedCard(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        brand: brand,
        holder: holder.toUpperCase(),
        number: numClean,
        expiry: expiry,
        cvv: cvv,
      ),
    ];
    state = state.copyWith(cards: next, activeCardIndex: next.length - 1);
    await _storage.write(
      key: 'dp_cards',
      value: jsonEncode(next.map((c) => c.toJson()).toList()),
    );
  }

  bool payQr(String merchant, double rubAmt) {
    if (state.cardFrozen || rubAmt <= 0 || rubAmt > state.rubBalance) return false;
    state = state.copyWith(
      rubBalance: state.rubBalance - rubAmt,
      transactions: [
        TxItem(
          title: merchant,
          subtitle: 'SBP Universal QR • Paid',
          rubAmount: -rubAmt,
          time: 'Just now',
        ),
        ...state.transactions,
      ],
    );
    return true;
  }

  bool sendHome(String recipient, String currency, double rubAmt, double payoutAmt) {
    if (rubAmt < 200 || rubAmt > state.rubBalance) return false;
    state = state.copyWith(
      rubBalance: state.rubBalance - rubAmt,
      transactions: [
        TxItem(
          title: 'Sent to $recipient',
          subtitle: '${payoutAmt.toStringAsFixed(0)} $currency • Instant',
          rubAmount: -rubAmt,
          time: 'Just now',
        ),
        ...state.transactions,
      ],
    );
    return true;
  }

  void loadInr(double inrAmt, String purposeCode) {
    final rate = state.rubToInr > 0 ? state.rubToInr : 1.13;
    final rubAdded = inrAmt / rate;
    state = state.copyWith(
      rubBalance: state.rubBalance + rubAdded,
      transactions: [
        TxItem(
          title: 'Loaded via Indian UPI',
          subtitle: '₹${inrAmt.toStringAsFixed(0)} INR • LRS $purposeCode',
          rubAmount: rubAdded,
          time: 'Just now',
        ),
        ...state.transactions,
      ],
    );
  }
}

final dostPayProvider = StateNotifierProvider<DostPayNotifier, DostPayState>(
  (ref) => DostPayNotifier(),
);
