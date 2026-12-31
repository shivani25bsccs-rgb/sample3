import 'package:material_ui/material_ui.dart';

import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_pill.dart';
import '../widgets/visit_customer_card.dart';

class BeatHomeScreen extends StatelessWidget {
  const BeatHomeScreen({
    super.key,
    required this.onSignOut,
  });

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Today\'s Beat',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFE5F0FF),
              child: Text(
                'AK',
                style: TextStyle(
                  color: Color(0xFF146EF5),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          isWide ? 32 : 20,
          24,
          isWide ? 32 : 20,
          32,
        ),
        children: [
          _HeroCard(isWide: isWide),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Today at a glance',
            subtitle: 'Keep your route and visits moving.',
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: isWide ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: isWide ? 1.55 : 1.25,
            children: const [
              StatCard(
                icon: Icons.storefront_outlined,
                label: 'Assigned',
                value: '12',
                accent: Color(0xFF146EF5),
              ),
              StatCard(
                icon: Icons.check_circle_outline,
                label: 'Completed',
                value: '5',
                accent: Color(0xFF12A594),
              ),
              StatCard(
                icon: Icons.pending_actions_outlined,
                label: 'Remaining',
                value: '7',
                accent: Color(0xFFF59E0B),
              ),
              StatCard(
                icon: Icons.trending_up_rounded,
                label: 'Coverage',
                value: '42%',
                accent: Color(0xFF7C3AED),
              ),
            ],
          ),
          const SizedBox(height: 26),
          const SectionHeader(
            title: 'Next visits',
            subtitle: 'Your upcoming customer stops.',
            actionLabel: 'View route',
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: const [
              VisitCustomerCard(
                name: 'GreenMart Retail',
                address: '12 Market Road, Sector 8',
                sequence: '01',
                status: VisitStatusPill(
                  label: 'Next',
                  color: Color(0xFF146EF5),
                ),
              ),
              VisitCustomerCard(
                name: 'Nova Essentials',
                address: '44 Station Avenue',
                sequence: '02',
                status: VisitStatusPill(
                  label: 'Upcoming',
                  color: Color(0xFF64748B),
                ),
              ),
              VisitCustomerCard(
                name: 'City Basket',
                address: '6 Lakeview Colony',
                sequence: '03',
                status: VisitStatusPill(
                  label: 'Upcoming',
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF146EF5), Color(0xFF084CB4)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x25146EF5),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: isWide
          ? Row(
              children: [
                Expanded(child: _HeroCopy()),
                const SizedBox(width: 32),
                const _HeroProgress(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _HeroCopy(),
                const SizedBox(height: 24),
                const _HeroProgress(),
              ],
            ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'GOOD MORNING, AARAV',
          style: TextStyle(
            color: Color(0xFFCEE2FF),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your field day starts here.',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Central Market beat · 12 customers scheduled',
          style: TextStyle(color: Color(0xFFDCEAFF), fontSize: 14),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: () {},
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF146EF5),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start beat'),
        ),
      ],
    );
  }
}

class _HeroProgress extends StatelessWidget {
  const _HeroProgress();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x22FFFFFF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0x33FFFFFF)),
      ),
      child: const Column(
        children: [
          Text(
            '42%',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Beat completion',
            style: TextStyle(color: Color(0xFFDCEAFF)),
          ),
        ],
      ),
    );
  }
}
