import 'package:material_ui/material_ui.dart';

import '../widgets/section_header.dart';

class SyncScreen extends StatelessWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Sync',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(isWide ? 32 : 20, 24, isWide ? 32 : 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5EAF1)),
            ),
            child: Column(
              children: [
                Container(
                  width: 74,
                  height: 74,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5F0FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_done_rounded,
                    color: Color(0xFF146EF5),
                    size: 38,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Everything is up to date',
                  style: TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Last synced today at 10:42 AM',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.sync_rounded),
                  label: const Text('Sync now'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          const SectionHeader(
            title: 'Sync status',
            subtitle: 'Recent synchronization details.',
          ),
          const SizedBox(height: 14),
          const _SyncRow(
            icon: Icons.check_circle_outline_rounded,
            title: 'Beat plans',
            detail: '12 records synced',
          ),
          const _SyncRow(
            icon: Icons.check_circle_outline_rounded,
            title: 'Visit records',
            detail: '5 records synced',
          ),
          const _SyncRow(
            icon: Icons.check_circle_outline_rounded,
            title: 'Customer updates',
            detail: 'No pending changes',
          ),
        ],
      ),
    );
  }
}

class _SyncRow extends StatelessWidget {
  const _SyncRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF12A594)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
        ],
      ),
    );
  }
}
