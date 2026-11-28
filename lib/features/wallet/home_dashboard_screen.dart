import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/state/app_state.dart';

class DostPayLogoBadge extends StatelessWidget {
  final double size;
  const DostPayLogoBadge({super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: const Color(0xFF93C5FD), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.18),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _RibbonLogoPainter(),
      ),
    );
  }
}

class _RibbonLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final topPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0052D4), Color(0xFF00B4DB)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final topPath = Path()
      ..moveTo(w * 0.22, h * 0.48)
      ..lineTo(w * 0.58, h * 0.16)
      ..lineTo(w * 0.78, h * 0.16)
      ..lineTo(w * 0.34, h * 0.58)
      ..close();
    canvas.drawPath(topPath, topPaint);

    final midPath = Path()
      ..moveTo(w * 0.38, h * 0.64)
      ..lineTo(w * 0.58, h * 0.45)
      ..lineTo(w * 0.78, h * 0.45)
      ..lineTo(w * 0.50, h * 0.73)
      ..close();
    canvas.drawPath(midPath, topPaint);

    final darkPaint = Paint()..color = const Color(0xFF0039A6);
    final botPath = Path()
      ..moveTo(w * 0.50, h * 0.73)
      ..lineTo(w * 0.62, h * 0.62)
      ..lineTo(w * 0.78, h * 0.84)
      ..lineTo(w * 0.58, h * 0.84)
      ..close();
    canvas.drawPath(botPath, darkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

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
    final cardBg = Theme.of(context).cardColor;
    final border = Theme.of(context).dividerColor;
    final muted = state.isDarkMode ? const Color(0xFF8B98B8) : const Color(0xFF64748B);

    return RefreshIndicator(
      onRefresh: () => notifier.fetchLiveRates(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              const DostPayLogoBadge(size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DostPay', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                    Text('SBP + Mir • Russia ⇄ India', style: TextStyle(fontSize: 11.5, color: muted)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => notifier.toggleTheme(),
                icon: Icon(state.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 20),
                tooltip: 'Theme',
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _modeChip('Worker', state.mode == UserMode.worker, () => notifier.toggleMode(UserMode.worker), muted),
                    _modeChip('Student', state.mode == UserMode.student, () => notifier.toggleMode(UserMode.student), muted),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/login'),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: cardBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.5)),
                  ),
                  child: const Icon(Icons.person_rounded, size: 19, color: Color(0xFF2563EB)),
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
                colors: [Color(0xFF2563EB), Color(0xFF1D4ED8), Color(0xFF0F172A)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withOpacity(0.28),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text('Russia Wallet Balance (RUB)', style: TextStyle(color: Color(0xFFDBEAFE), fontSize: 13)),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => setState(() => _hideBalance = !_hideBalance),
                      child: Icon(_hideBalance ? Icons.visibility_off : Icons.visibility, color: const Color(0xFFDBEAFE), size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _hideBalance ? '₽ ••••••' : '₽ ${state.rubBalance.toStringAsFixed(0)}',
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  _hideBalance ? '≈ ₹ ••••• INR' : '≈ ₹ ${inrTotal.toStringAsFixed(0)} INR',
                  style: const TextStyle(color: Color(0xFF6EE7B7), fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: state.isLiveRate ? const Color(0xFF34D399) : Colors.amber,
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
                            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.refresh_rounded, color: Colors.white, size: 18),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Row(
            children: [
              _actionTile(Icons.qr_code_scanner_rounded, 'Scan QR', const Color(0xFF2563EB), () => widget.onNavigate(1), cardBg, border),
              const SizedBox(width: 10),
              _actionTile(Icons.send_rounded, 'Send Home', const Color(0xFF059669), () => widget.onNavigate(2), cardBg, border),
              const SizedBox(width: 10),
              _actionTile(Icons.add_card_rounded, 'Load INR', const Color(0xFFD97706), () => widget.onNavigate(3), cardBg, border),
              const SizedBox(width: 10),
              _actionTile(Icons.credit_card_rounded, 'Mir Card', const Color(0xFFDB2777), () => widget.onNavigate(4), cardBg, border),
            ],
          ),
          const SizedBox(height: 22),

          Row(
            children: [
              const Text('Recent Activity', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text('${state.transactions.length} items', style: TextStyle(fontSize: 12, color: muted)),
            ],
          ),
          const SizedBox(height: 10),

          ...state.transactions.map((tx) {
            final isCredit = tx.rubAmount >= 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: (isCredit ? const Color(0xFF059669) : const Color(0xFF2563EB)).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isCredit ? Icons.south_west_rounded : Icons.north_east_rounded,
                      color: isCredit ? const Color(0xFF059669) : const Color(0xFF2563EB),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tx.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                        const SizedBox(height: 2),
                        Text('${tx.subtitle} • ${tx.time}', style: TextStyle(fontSize: 12, color: muted)),
                      ],
                    ),
                  ),
                  Text(
                    '${isCredit ? "+" : "-"}₽ ${tx.rubAmount.abs().toStringAsFixed(0)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: isCredit ? const Color(0xFF059669) : Theme.of(context).colorScheme.onSurface,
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

  Widget _modeChip(String label, bool active, VoidCallback onTap, Color muted) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? Colors.white : muted),
        ),
      ),
    );
  }

  Widget _actionTile(IconData icon, String label, Color color, VoidCallback onTap, Color cardBg, Color border) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withOpacity(0.12), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
