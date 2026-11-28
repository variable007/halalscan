import 'package:flutter/material.dart';

import '../../theme/ui.dart';
import 'v2_tokens.dart';

/// Skeleton list shown while history loads. Card geometry matches the real
/// `V2HistoryCard` (52px tile + 3 text lines) so the layout does not jump
/// when data arrives.
class V2HistorySkeleton extends StatefulWidget {
  const V2HistorySkeleton({super.key});

  @override
  State<V2HistorySkeleton> createState() => _V2HistorySkeletonState();
}

class _V2HistorySkeletonState extends State<V2HistorySkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // loading banner
        Container(
          margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: V2.ink,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation(Color(0xFF2FBD85)),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Loading scan history…',
                        style: tx(
                            size: 13.5,
                            weight: FontWeight.w700,
                            color: Colors.white)),
                    const SizedBox(height: 1),
                    Text('Reading local data on this device',
                        style: tx(size: 12, color: Color(0xFFA9C8B4))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // skeleton cards
        ...List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) => Container(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                decoration: BoxDecoration(
                  color: V2.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: V2.line),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _shimmer(52, 52, radius: 14),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _line(11, 0.72),
                          const SizedBox(height: 9),
                          _line(11, 0.38),
                          const SizedBox(height: 9),
                          _line(11, 0.56),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _deco(double radius) {
    final v = _c.value;
    const base = Color(0xFFE6EEE8);
    const hi = Color(0xFFF2F7F3);
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment(-1 + 2 * v, 0),
        end: Alignment(1 + 2 * v, 0),
        colors: const [base, hi, base],
        stops: const [0.35, 0.5, 0.65],
      ),
    );
  }

  /// Fixed-size shimmer block (e.g. the 52px tile).
  Widget _shimmer(double w, double h, {double radius = 8}) => SizedBox(
        width: w,
        height: h,
        child: DecoratedBox(decoration: _deco(radius)),
      );

  /// Full-width text line narrowed to [factor] of the available width.
  Widget _line(double h, double factor) => FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: factor,
        child: SizedBox(height: h, child: DecoratedBox(decoration: _deco(8))),
      );
}
