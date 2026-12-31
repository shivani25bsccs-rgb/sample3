import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/visit_store.dart';
import '../widgets/section_header.dart';
import 'visit_check_in_screen.dart';

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key});

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  final _store = VisitStore();
  List<Visit> _visits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final visits = await _store.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _visits = visits;
      _loading = false;
    });
  }

  Future<void> _openVisit(Visit visit) async {
    final updated = await Navigator.of(context).push<Visit>(
      MaterialPageRoute(
        builder: (_) => VisitCheckInScreen(visit: visit),
      ),
    );
    if (updated != null) {
      setState(() {
        _visits = [
          updated,
          ..._visits.where((item) => item.id != updated.id),
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Visits',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Visit history',
            onPressed: () {},
            icon: const Icon(Icons.history_rounded),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 20,
                24,
                isWide ? 32 : 20,
                32,
              ),
              children: [
                const SectionHeader(
                  title: 'Visit activity',
                  subtitle: 'Track completed and pending customer visits.',
                ),
                const SizedBox(height: 18),
                _VisitTimeline(
                  visits: _visits,
                  onVisit: _openVisit,
                ),
              ],
            ),
    );
  }
}

class _VisitTimeline extends StatelessWidget {
  const _VisitTimeline({
    required this.visits,
    required this.onVisit,
  });

  final List<Visit> visits;
  final ValueChanged<Visit> onVisit;

  @override
  Widget build(BuildContext context) {
    final displayVisits = visits.isEmpty
        ? <Visit>[
            Visit(
              id: 'sample-1',
              beatId: 'beat-1',
              customerId: 'customer-1',
              status: VisitStatus.planned,
              plannedAt: DateTime.now(),
            ),
          ]
        : visits;

    return Column(
      children: displayVisits
          .map(
            (visit) => InkWell(
              onTap: () => onVisit(visit),
              child: _VisitTile(
                time: _formatTime(visit.plannedAt),
                name: 'Retailer ${visit.customerId}',
                detail: visit.note?.isNotEmpty == true
                    ? visit.note!
                    : visit.status.name,
                status: visit.status.name,
                color: visit.status == VisitStatus.completed
                    ? const Color(0xFF12A594)
                    : visit.status == VisitStatus.inProgress
                        ? const Color(0xFF146EF5)
                        : const Color(0xFFF59E0B),
                icon: visit.status == VisitStatus.completed
                    ? Icons.check_rounded
                    : Icons.location_on_rounded,
              ),
            ),
          )
          .toList(),
    );
  }

  String _formatTime(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({
    required this.time,
    required this.name,
    required this.detail,
    required this.status,
    required this.color,
    required this.icon,
  });

  final String time;
  final String name;
  final String detail;
  final String status;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Text(
              time,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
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
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
