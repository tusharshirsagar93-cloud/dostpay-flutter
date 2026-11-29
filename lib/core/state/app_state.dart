import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UserMode { worker, student }
enum PlanTier { free, plus, pro }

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
  final String rateUpdatedAt;
  final List<TxItem> transactions;

  const DostPayState({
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
    this.rateUpdatedAt = 'Cached',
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
    String? rateUpdatedAt,
    List<TxItem>? transactions,
  }) {
    return DostPayState(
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
      rateUpdatedAt: rateUpdatedAt ?? this.rateUpdatedAt,
      transactions: transactions ?? this.transactions,
    );
  }
}

class DostPayNotifier extends StateNotifier<DostPayState> {
  DostPayNotifier() : super(const DostPayState()) {
    fetchLiveRates();
  }

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 7),
      receiveTimeout: const Duration(seconds: 7),
    ),
  );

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

    try {
      final res2 = await _dio.get(
        'https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@latest/v1/currencies/rub.json',
      );
      final rub = res2.data?['rub'] as Map<String, dynamic>?;
      if (rub != null && rub['inr'] != null) {
        final now = DateTime.now();
        final hh = now.hour.toString().padLeft(2, '0');
        final mm = now.minute.toString().padLeft(2, '0');
        state = state.copyWith(
          rubToInr: (rub['inr'] as num).toDouble(),
          rubToUsd: (rub['usd'] as num?)?.toDouble() ?? state.rubToUsd,
          rubToBdt: (rub['bdt'] as num?)?.toDouble() ?? state.rubToBdt,
          rubToPkr: (rub['pkr'] as num?)?.toDouble() ?? state.rubToPkr,
          rubToNpr: (rub['npr'] as num?)?.toDouble() ?? state.rubToNpr,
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
  void signIn() => state = state.copyWith(isLoggedIn: true);
  void signOut() => state = state.copyWith(isLoggedIn: false);
  void completeKyc() => state = state.copyWith(kycVerified: true);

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
