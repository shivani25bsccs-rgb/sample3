import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class FieldSalesDashboardScreen extends StatefulWidget {
  const FieldSalesDashboardScreen({
    super.key,
    required this.onSignOut,
  });

  final VoidCallback onSignOut;

  @override
  State<FieldSalesDashboardScreen> createState() =>
      _FieldSalesDashboardScreenState();
}

class _FieldSalesDashboardScreenState
    extends State<FieldSalesDashboardScreen> {
  String _period = 'Today';
  int _selectedBar = 3;

  static const _periods = ['Today', 'Week', 'Month'];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final sales = _period == 'Today'
        ? const [18, 26, 22, 38, 31, 44, 36]
        : _period == 'Week'
            ? const [22, 34, 29, 48, 41, 55, 46]
            : const [28, 42, 35, 58, 47, 63, 52];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          isWide ? 32 : 18,
          22,
          isWide ? 32 : 18,
          32,
        ),
        children: [
          _DashboardHeader(
            period: _period,
            periods: _periods,
            onPeriodChanged: (period) => setState(() {
              _period = period;
              _selectedBar = 3;
            }),
          ),
          const SizedBox(height: 22),
          GridView.count(
            crossAxisCount: isWide ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: isWide ? 1.55 : 1.22,
            children: [
              _MetricCard(
                label: 'Total retailers',
                value: '248',
                trend: '+12 this month',
                icon: Icons.storefront_rounded,
                color: const Color(0xFF146EF5),
              ),
              _MetricCard(
                label: "Today's visits",
                value: '18',
                trend: '6 remaining',
                icon: Icons.route_rounded,
                color: const Color(0xFF7C3AED),
              ),
              _MetricCard(
                label: 'Completed visits',
                value: '12',
                trend: '67% completion',
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF12A594),
              ),
              _MetricCard(
                label: 'Pending visits',
                value: '6',
                trend: '2 due after 4 PM',
                icon: Icons.pending_actions_rounded,
                color: const Color(0xFFF59E0B),
              ),
              _MetricCard(
                label: 'Total orders',
                value: '86',
                trend: '+8 from yesterday',
                icon: Icons.receipt_long_rounded,
                color: const Color(0xFF0EA5E9),
              ),
              _MetricCard(
                label: 'Daily sales',
                value: '₹84.5K',
                trend: '+14.2% vs yesterday',
                icon: Icons.payments_rounded,
                color: const Color(0xFF10B981),
              ),
              _MetricCard(
                label: 'Monthly sales',
                value: '₹18.6L',
                trend: '76% of month target',
                icon: Icons.trending_up_rounded,
                color: const Color(0xFF2563EB),
              ),
              _MetricCard(
                label: 'Target achievement',
                value: '76%',
                trend: '₹5.4L remaining',
                icon: Icons.flag_rounded,
                color: const Color(0xFFF97316),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: _SalesChart(
                    period: _period,
                    values: sales,
                    selectedBar: _selectedBar,
                    onSelected: (index) =>
                        setState(() => _selectedBar = index),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  flex: 2,
                  child: const _TargetCard(),
                ),
              ],
            )
          else
            Column(
              children: [
                _SalesChart(
                  period: _period,
                  values: sales,
                  selectedBar: _selectedBar,
                  onSelected: (index) =>
                      setState(() => _selectedBar = index),
                ),
                const SizedBox(height: 18),
                const _TargetCard(),
              ],
            ),
          const SizedBox(height: 18),
          if (isWide)
            const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _VisitMixCard()),
                SizedBox(width: 18),
                Expanded(child: _RecentActivityCard()),
              ],
            )
          else
            const Column(
              children: [
                _VisitMixCard(),
                SizedBox(height: 18),
                _RecentActivityCard(),
              ],
            ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.period,
    required this.periods,
    required this.onPeriodChanged,
  });

  final String period;
  final List<String> periods;
  final ValueChanged<String> onPeriodChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good morning, Aarav',
                style: TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Here is how your team is performing.',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8EFF8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: periods
                .map(
                  (item) => InkWell(
                    onTap: () => onPeriodChanged(item),
                    borderRadius: BorderRadius.circular(9),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: item == period
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        boxShadow: item == period
                            ? const [
                                BoxShadow(
                                  color: Color(0x14000000),
                                  blurRadius: 8,
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        item,
                        style: TextStyle(
                          color: item == period
                              ? const Color(0xFF146EF5)
                              : const Color(0xFF64748B),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.trend,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String trend;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              const Icon(
                Icons.more_horiz_rounded,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF102A43),
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            trend,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SalesChart extends StatelessWidget {
  const _SalesChart({
    required this.period,
    required this.values,
    required this.selectedBar,
    required this.onSelected,
  });

  final String period;
  final List<int> values;
  final int selectedBar;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final labels = period == 'Today'
        ? const ['9a', '11a', '1p', '3p', '5p', '7p', 'Now']
        : period == 'Week'
            ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
            : const ['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W7'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sales performance',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Tap a column to inspect its value',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(values.length, (index) {
                final selected = selectedBar == index;
                final value = values[index];
                return Expanded(
                  child: GestureDetector(
                    onTap: () => onSelected(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 180),
                          style: TextStyle(
                            color: selected
                                ? const Color(0xFF146EF5)
                                : const Color(0xFF94A3B8),
                            fontSize: selected ? 12 : 10,
                            fontWeight: FontWeight.w700,
                          ),
                          child: Text('₹${value}K'),
                        ),
                        const SizedBox(height: 7),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          width: 30,
                          height: value * 2.7,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: selected
                                  ? const [
                                      Color(0xFF146EF5),
                                      Color(0xFF35A7FF),
                                    ]
                                  : const [
                                      Color(0xFFCDE1FF),
                                      Color(0xFFE5F0FF),
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          labels[index],
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF146EF5), Color(0xFF084CB4)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flag_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Monthly target',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            '76%',
            style: TextStyle(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            '₹18.6L achieved of ₹24.5L',
            style: TextStyle(color: Color(0xFFDCEAFF)),
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0.76,
              minHeight: 9,
              backgroundColor: Color(0x33FFFFFF),
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '₹5.9L to go',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitMixCard extends StatelessWidget {
  const _VisitMixCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Visit mix',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              SizedBox(
                width: 130,
                height: 130,
                child: CustomPaint(
                  painter: _DonutPainter(
                    values: const [67, 33],
                    colors: const [
                      Color(0xFF12A594),
                      Color(0xFFF59E0B),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      '18',
                      style: TextStyle(
                        color: Color(0xFF102A43),
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _LegendItem(
                      color: Color(0xFF12A594),
                      label: 'Completed',
                      value: '12',
                    ),
                    SizedBox(height: 14),
                    _LegendItem(
                      color: Color(0xFFF59E0B),
                      label: 'Pending',
                      value: '6',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF102A43),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RecentActivityCard extends StatelessWidget {
  const _RecentActivityCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent activity',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 16),
          _ActivityRow(
            icon: Icons.check_circle_rounded,
            color: Color(0xFF12A594),
            title: 'GreenMart Retail',
            detail: 'Visit completed · 9:15 AM',
          ),
          _ActivityRow(
            icon: Icons.receipt_long_rounded,
            color: Color(0xFF146EF5),
            title: 'Nova Essentials',
            detail: 'Order placed · 10:30 AM',
          ),
          _ActivityRow(
            icon: Icons.location_on_rounded,
            color: Color(0xFFF59E0B),
            title: 'City Basket',
            detail: 'Check-in recorded · 11:45 AM',
          ),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.values,
    required this.colors,
  });

  final List<int> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<int>(0, (sum, value) => sum + value);
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = 2 * math.pi * values[i] / total;
      paint.color = colors[i];
      canvas.drawArc(rect.deflate(10), start + 0.04, sweep - 0.08, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values;
}
