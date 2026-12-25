import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:harvestlist/theme.dart';
import 'package:harvestlist/screens/log_receipt_sheet.dart';
import 'package:harvestlist/widgets/location_zip_badge.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  var _animateChart = false;

  var _todaySaved = 14.25;
  var _todayScannedItems = 8;
  var _todayStore = 'Aldi';
  var _todayReferenceStore = 'Publix';

  static const _kpiTotalSavedThisYear = 1240.50;

  static const List<_MonthlySavingsPoint> _last6Months = [
    _MonthlySavingsPoint('May', 142.35),
    _MonthlySavingsPoint('Jun', 198.10),
    _MonthlySavingsPoint('Jul', 165.80),
    _MonthlySavingsPoint('Aug', 224.60),
    _MonthlySavingsPoint('Sep', 176.25),
    _MonthlySavingsPoint('Oct', 233.40),
  ];

  static const List<_RecentWin> _recentWins = [
    _RecentWin(item: 'Greek Yogurt (32 oz)', fromStore: 'Publix', toStore: 'Aldi', saved: 3.18),
    _RecentWin(item: 'Chicken Breast (3 lb pack)', fromStore: 'Publix', toStore: 'Walmart', saved: 5.42),
    _RecentWin(item: 'Avocados (bag of 6)', fromStore: 'Walmart', toStore: 'Aldi', saved: 2.05),
    _RecentWin(item: 'Sparkling Water (12-pack)', fromStore: 'Publix', toStore: 'Walmart', saved: 4.11),
    _RecentWin(item: 'Whole Bean Coffee (12 oz)', fromStore: 'Publix', toStore: 'Aldi', saved: 3.76),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _animateChart = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Future<void> openLogReceipt() async {
      final result = await LogReceiptSheet.show(context);
      if (!mounted || result == null) return;
      setState(() {
        _todaySaved = result.savedToday;
        _todayScannedItems = result.scannedItems;
        _todayStore = result.store;
        _todayReferenceStore = result.referenceStore;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mock Action: Logged \$${result.savedToday.toStringAsFixed(2)} saved today.'),
          backgroundColor: cs.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSpacing.paddingLg,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('Savings Dashboard', style: context.textStyles.headlineMedium!.bold.withColor(cs.onSurface))),
                        LocationZipBadge(),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text('Track wins, trends, and smarter swaps', style: context.textStyles.bodyMedium!.withColor(cs.onSurfaceVariant)),
                    const SizedBox(height: AppSpacing.lg),
                    TodaysTripSavingsCard(
                      savedToday: _todaySaved,
                      scannedItems: _todayScannedItems,
                      store: _todayStore,
                      referenceStore: _todayReferenceStore,
                      onLogReceipt: openLogReceipt,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SavingsKpiCard(totalSavedThisYear: _kpiTotalSavedThisYear),
                    const SizedBox(height: AppSpacing.lg),
                    SavingsChartCard(points: _last6Months, animate: _animateChart),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Recent Wins', style: context.textStyles.titleLarge!.bold.withColor(cs.onSurface)),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
              sliver: SliverList.separated(
                itemCount: _recentWins.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) => RecentWinTile(win: _recentWins[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TodaysTripSavingsCard extends StatelessWidget {
  final double savedToday;
  final int scannedItems;
  final String store;
  final String referenceStore;
  final VoidCallback onLogReceipt;

  const TodaysTripSavingsCard({super.key, required this.savedToday, required this.scannedItems, required this.store, required this.referenceStore, required this.onLogReceipt});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text("Today's Trip Savings", style: context.textStyles.titleMedium!.bold.withColor(cs.onSurface))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
                child: Text('Today', style: context.textStyles.labelMedium!.bold.withColor(cs.onPrimaryContainer)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('\$${savedToday.toStringAsFixed(2)} Saved Today', style: context.textStyles.headlineSmall!.bold.withColor(cs.onSurface)),
          const SizedBox(height: 6),
          Text('Scanned $scannedItems items at $store vs. $referenceStore reference prices.', style: context.textStyles.bodyMedium!.withColor(cs.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onLogReceipt,
              icon: Icon(Icons.add_rounded, color: cs.onPrimary),
              label: Text("Log Today's Receipt", style: context.textStyles.labelLarge!.bold.withColor(cs.onPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}

class SavingsKpiCard extends StatelessWidget {
  final double totalSavedThisYear;

  const SavingsKpiCard({super.key, required this.totalSavedThisYear});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primaryContainer, cs.primaryContainer.withValues(alpha: 0.55)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: cs.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.savings_outlined, color: cs.primary, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Saved This Year', style: context.textStyles.labelLarge!.withColor(cs.onPrimaryContainer)),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: totalSavedThisYear),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    final formatted = value.toStringAsFixed(2);
                    return Text('\$$formatted', style: context.textStyles.displaySmall!.bold.withColor(cs.onPrimaryContainer));
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Nice work—your swaps are adding up fast. Keep checking other stores for staples.',
                  style: context.textStyles.bodySmall!.withColor(cs.onPrimaryContainer.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum SavingsChartMode { monthlyTotal, cumulativeTrend, perTrip }

class SavingsChartCard extends StatefulWidget {
  final List<_MonthlySavingsPoint> points;
  final bool animate;

  const SavingsChartCard({super.key, required this.points, required this.animate});

  @override
  State<SavingsChartCard> createState() => _SavingsChartCardState();
}

class _SavingsChartCardState extends State<SavingsChartCard> {
  var _mode = SavingsChartMode.monthlyTotal;
  int? _selectedIndex;

  void _selectIndex(int index) => setState(() => _selectedIndex = index);

  void _clearSelection() => setState(() => _selectedIndex = null);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final points = widget.points;

    final maxValue = points.map((p) => p.amount).fold<double>(0, math.max);

    final cumulativePoints = <_MonthlySavingsPoint>[];
    var running = 0.0;
    for (final p in points) {
      running += p.amount;
      cumulativePoints.add(_MonthlySavingsPoint(p.month, running));
    }

    const mockTripsPerMonth = [6, 7, 6, 8, 7, 8];
    final perTripPoints = <_MonthlySavingsPoint>[];
    for (int i = 0; i < points.length; i++) {
      final trips = mockTripsPerMonth[i.clamp(0, mockTripsPerMonth.length - 1)];
      perTripPoints.add(_MonthlySavingsPoint(points[i].month, points[i].amount / trips));
    }

    List<_MonthlySavingsPoint> activeLinePoints = switch (_mode) {
      SavingsChartMode.monthlyTotal => points,
      SavingsChartMode.cumulativeTrend => cumulativePoints,
      SavingsChartMode.perTrip => perTripPoints,
    };

    String tooltipTextForIndex(int index) {
      final p = points[index];
      return switch (_mode) {
        SavingsChartMode.monthlyTotal => '${p.month}: \$${p.amount.toStringAsFixed(2)}',
        SavingsChartMode.cumulativeTrend => '${p.month}: \$${cumulativePoints[index].amount.toStringAsFixed(2)} cumulative',
        SavingsChartMode.perTrip => '${p.month}: \$${perTripPoints[index].amount.toStringAsFixed(2)} / trip',
      };
    }

    Widget tooltipChip() {
      if (_selectedIndex == null) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
          child: Text(tooltipTextForIndex(_selectedIndex!), style: context.textStyles.labelMedium!.bold.withColor(cs.onPrimaryContainer)),
        ),
      );
    }

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(color: cs.surface, borderRadius: BorderRadius.circular(AppRadius.xl), border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Last 6 Months', style: context.textStyles.titleMedium!.bold.withColor(cs.onSurface))),
              tooltipChip(),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<SavingsChartMode>(
            segments: const [
              ButtonSegment(value: SavingsChartMode.monthlyTotal, label: Text('Monthly Total')),
              ButtonSegment(value: SavingsChartMode.cumulativeTrend, label: Text('Cumulative Trend')),
              ButtonSegment(value: SavingsChartMode.perTrip, label: Text('Per Trip')),
            ],
            selected: {_mode},
            showSelectedIcon: false,
            onSelectionChanged: (values) {
              setState(() {
                _mode = values.first;
                _selectedIndex = null;
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _mode == SavingsChartMode.monthlyTotal
                ? SizedBox(
                    key: const ValueKey('bars'),
                    height: 168,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (int i = 0; i < points.length; i++) ...[
                          Expanded(
                            child: _SavingsBar(
                              month: points[i].month,
                              value: points[i].amount,
                              maxValue: maxValue,
                              animate: widget.animate,
                              selected: _selectedIndex == i,
                              onTap: () => _selectIndex(i),
                            ),
                          ),
                          if (i != points.length - 1) const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                    ),
                  )
                : SizedBox(
                    key: const ValueKey('line'),
                    height: 180,
                    width: double.infinity,
                    child: _InteractiveSavingsLineChart(
                      points: activeLinePoints,
                      mode: _mode,
                      onSelectIndex: _selectIndex,
                      onClearSelection: _clearSelection,
                      selectedIndex: _selectedIndex,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InteractiveSavingsLineChart extends StatelessWidget {
  final List<_MonthlySavingsPoint> points;
  final SavingsChartMode mode;
  final ValueChanged<int> onSelectIndex;
  final VoidCallback onClearSelection;
  final int? selectedIndex;

  const _InteractiveSavingsLineChart({required this.points, required this.mode, required this.onSelectIndex, required this.onClearSelection, required this.selectedIndex});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final offsets = SavingsLineChartPainter.computeOffsets(points, size);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            if (offsets.isEmpty) return;
            final local = details.localPosition;
            var bestIndex = 0;
            var bestDist = double.infinity;
            for (int i = 0; i < offsets.length; i++) {
              final dx = (offsets[i].dx - local.dx).abs();
              if (dx < bestDist) {
                bestDist = dx;
                bestIndex = i;
              }
            }
            onSelectIndex(bestIndex);
          },
          onLongPress: onClearSelection,
          child: CustomPaint(
            painter: SavingsLineChartPainter(
              points: points,
              lineColor: cs.primary,
              fillColor: cs.primary.withValues(alpha: 0.12),
              gridColor: cs.outlineVariant.withValues(alpha: 0.25),
              highlightedIndex: selectedIndex,
            ),
          ),
        );
      },
    );
  }
}

class _SavingsBar extends StatelessWidget {
  final String month;
  final double value;
  final double maxValue;
  final bool animate;
  final bool selected;
  final VoidCallback onTap;

  const _SavingsBar({required this.month, required this.value, required this.maxValue, required this.animate, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final target = maxValue <= 0 ? 0.0 : (value / maxValue).clamp(0.0, 1.0);

    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: animate ? target : 0),
                duration: const Duration(milliseconds: 850),
                curve: Curves.easeOutCubic,
                builder: (context, heightFactor, _) {
                  return FractionallySizedBox(
                    heightFactor: heightFactor,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [cs.primary, cs.secondary], begin: Alignment.topCenter, end: Alignment.bottomCenter),
                        borderRadius: BorderRadius.circular(999),
                        border: selected ? Border.all(color: cs.onPrimary.withValues(alpha: 0.8), width: 1.2) : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(month, style: context.textStyles.labelSmall!.withColor(selected ? cs.onSurface : cs.onSurfaceVariant), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class SavingsLineChartPainter extends CustomPainter {
  final List<_MonthlySavingsPoint> points;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final int? highlightedIndex;

  SavingsLineChartPainter({required this.points, required this.lineColor, required this.fillColor, required this.gridColor, this.highlightedIndex});

  static List<Offset> computeOffsets(List<_MonthlySavingsPoint> points, Size size) {
    if (points.isEmpty) return const [];
    final maxValue = points.map((p) => p.amount).fold<double>(0, math.max);
    final minValue = points.map((p) => p.amount).fold<double>(double.infinity, math.min);
    final range = (maxValue - minValue).abs() < 0.0001 ? 1.0 : (maxValue - minValue);

    final pts = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1 ? size.width / 2 : (size.width * (i / (points.length - 1)));
      final normalized = (points[i].amount - minValue) / range;
      final y = size.height - (normalized * size.height);
      pts.add(Offset(x, y));
    }
    return pts;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final gridPaint = Paint()..color = gridColor..strokeWidth = 1;
    for (int i = 1; i <= 2; i++) {
      final y = size.height * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pts = computeOffsets(points, size);

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final cur = pts[i];
      final ctrl1 = Offset((prev.dx + cur.dx) / 2, prev.dy);
      final ctrl2 = Offset((prev.dx + cur.dx) / 2, cur.dy);
      path.cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, cur.dx, cur.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    canvas.drawPath(fillPath, Paint()..color = fillColor..style = PaintingStyle.fill);
    canvas.drawPath(path, Paint()..color = lineColor..strokeWidth = 2.25..style = PaintingStyle.stroke..strokeCap = StrokeCap.round);

    final dotPaint = Paint()..color = lineColor;
    for (int i = 0; i < pts.length; i++) {
      final r = highlightedIndex == i ? 5.0 : 3.25;
      canvas.drawCircle(pts[i], r, dotPaint);
      if (highlightedIndex == i) {
        canvas.drawCircle(pts[i], r + 3, Paint()..color = lineColor.withValues(alpha: 0.18));
      }
    }
  }

  @override
  bool shouldRepaint(covariant SavingsLineChartPainter oldDelegate) => oldDelegate.points != points || oldDelegate.lineColor != lineColor || oldDelegate.fillColor != fillColor || oldDelegate.gridColor != gridColor || oldDelegate.highlightedIndex != highlightedIndex;
}

class RecentWinTile extends StatelessWidget {
  final _RecentWin win;

  const RecentWinTile({super.key, required this.win});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: AppSpacing.paddingLg,
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: cs.tertiaryContainer, borderRadius: BorderRadius.circular(14)),
            child: Icon(Icons.trending_down, color: cs.onTertiaryContainer, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(win.item, style: context.textStyles.titleSmall!.bold.withColor(cs.onSurface), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: Text('${win.fromStore} → ${win.toStore}', style: context.textStyles.bodySmall!.withColor(cs.onSurfaceVariant), overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: BorderRadius.circular(999)),
                      child: Text('Saved \$${win.saved.toStringAsFixed(2)}', style: context.textStyles.labelMedium!.bold.withColor(cs.onPrimaryContainer)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlySavingsPoint {
  final String month;
  final double amount;

  const _MonthlySavingsPoint(this.month, this.amount);
}

class _RecentWin {
  final String item;
  final String fromStore;
  final String toStore;
  final double saved;

  const _RecentWin({required this.item, required this.fromStore, required this.toStore, required this.saved});
}
