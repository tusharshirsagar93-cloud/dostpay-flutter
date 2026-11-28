import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';

class HomeDashboardScreen extends ConsumerStatefulWidget {
  final void Function(int) onNavigate;
  const HomeDashboardScreen({super.key, required this.onNavigate});

  @override
  ConsumerState<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends ConsumerState<HomeDashboardScreen> {
  bool _hideBalance = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dostPayProvider);
    final notifier = ref.read(dostPayProvider.notifier);
    final inrTotal = state.rubBalance * state.rubToInr;

    return RefreshIndicator(
      onRefresh: () => notifier.fetchLiveRates(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF5B6BFF), Color(0xFF10B981)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(child: Text('DP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.6))),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DostPay',
                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'SBP + Mir • Russia ⇄ India',
                      style: TextStyle(fontSize: 12, color: Color(0xFF8B98B8)),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF131B31),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFF232E4D)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _modeChip(
                      'Worker',
                      state.mode == UserMode.worker,
                      () => notifier.toggleMode(UserMode.worker),
                    ),
                    _modeChip(
                      'Student',
                      state.mode == UserMode.student,
                      () => notifier.toggleMode(UserMode.student),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/login'),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF131B31),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF5B6BFF).withOpacity(0.6)),
                  ),
                  child: const Icon(Icons.person_rounded, size: 20, color: Color(0xFF8C9AFF)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3343D6), Color(0xFF1D287A), Color(0xFF0E153A)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF5B6BFF).withOpacity(0.45)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4F46E5).withOpacity(0.28),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Russia Wallet Balance (RUB)',
                      style: TextStyle(color: Color(0xFFC7D2FE), fontSize: 13),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _hideBalance = !_hideBalance),
                      child: Icon(
                        _hideBalance ? Icons.visibility_off : Icons.visibility,
                        color: const Color(0xFFC7D2FE),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _hideBalance ? '₽ ••••••' : '₽ ${state.rubBalance.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _hideBalance
                      ? '≈ ₹ ••••• INR'
                      : '≈ ₹ ${inrTotal.toStringAsFixed(0)} INR',
                  style: const TextStyle(
                    color: Color(0xFF6EE7B7),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: state.isLiveRate
                              ? const Color(0xFF10B981)
                              : Colors.amber,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '1 RUB = ₹${state.rubToInr.toStringAsFixed(4)} • ${state.isLiveRate ? "Live" : "Cached"} (${state.rateUpdatedAt})',
                          style: const TextStyle(fontSize: 12, color: Colors.white),
                        ),
                      ),
                      GestureDetector(
                        onTap: state.isRateLoading ? null : () => notifier.fetchLiveRates(),
                        child: state.isRateLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              _actionTile(
                icon: Icons.qr_code_scanner_rounded,
                label: 'Scan QR',
                color: const Color(0xFF5B6BFF),
                onTap: () => widget.onNavigate(1),
              ),
              const SizedBox(width: 10),
              _actionTile(
                icon: Icons.send_rounded,
                label: 'Send Home',
                color: const Color(0xFF10B981),
                onTap: () => widget.onNavigate(2),
              ),
              const SizedBox(width: 10),
              _actionTile(
                icon: Icons.add_card_rounded,
                label: 'Load INR',
                color: const Color(0xFFF59E0B),
                onTap: () => widget.onNavigate(3),
              ),
              const SizedBox(width: 10),
              _actionTile(
                icon: Icons.credit_card_rounded,
                label: 'Mir Card',
                color: const Color(0xFFEC4899),
                onTap: () => widget.onNavigate(4),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              const Text(
                'Recent Activity',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${state.transactions.length} items',
                style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B8)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          ...state.transactions.map((tx) {
            final isCredit = tx.rubAmount >= 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF131B31),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF232E4D)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (isCredit ? const Color(0xFF10B981) : const Color(0xFF5B6BFF))
                          .withOpacity(0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
                      color: isCredit ? const Color(0xFF34D399) : const Color(0xFF8C9AFF),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.title,
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${tx.subtitle} • ${tx.time}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF8B98B8)),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${isCredit ? "+" : "-"}₽ ${tx.rubAmount.abs().toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isCredit ? const Color(0xFF34D399) : Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _modeChip(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF5B6BFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : const Color(0xFF8B98B8),
          ),
        ),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF131B31),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF232E4D)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
