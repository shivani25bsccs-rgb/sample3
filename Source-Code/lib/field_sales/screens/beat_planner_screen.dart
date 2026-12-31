import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/beat_plan_store.dart';
import '../services/retailer_store.dart';
import 'route_optimizer_screen.dart';

class BeatPlannerScreen extends StatefulWidget {
  const BeatPlannerScreen({super.key});

  @override
  State<BeatPlannerScreen> createState() => _BeatPlannerScreenState();
}

class _BeatPlannerScreenState extends State<BeatPlannerScreen> {
  final _planStore = BeatPlanStore();
  final _retailerStore = RetailerStore();
  List<PlannedVisit> _visits = [];
  List<Retailer> _retailers = [];
  bool _loading = true;
  bool _weekly = false;
  DateTime _selectedDate = DateTime.now();
  String _areaFilter = 'All areas';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _planStore.load(),
      _retailerStore.load(),
    ]);
    if (!mounted) {
      return;
    }
    setState(() {
      _visits = results[0] as List<PlannedVisit>;
      _retailers = results[1] as List<Retailer>;
      _loading = false;
    });
  }

  Future<void> _save(List<PlannedVisit> visits) async {
    setState(() => _visits = visits);
    await _planStore.save(visits);
  }

  DateTime get _periodEnd =>
      _weekly ? _selectedDate.add(const Duration(days: 6)) : _selectedDate;

  bool _inPeriod(PlannedVisit visit) {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final end = DateTime(_periodEnd.year, _periodEnd.month, _periodEnd.day)
        .add(const Duration(days: 1));
    return !visit.scheduledAt.isBefore(start) &&
        visit.scheduledAt.isBefore(end);
  }

  List<PlannedVisit> get _visibleVisits => _visits
      .where(_inPeriod)
      .where(
        (visit) =>
            _areaFilter == 'All areas' || visit.area == _areaFilter,
      )
      .toList()
    ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  Future<void> _openVisitEditor([PlannedVisit? visit]) async {
    final saved = await showDialog<PlannedVisit>(
      context: context,
      builder: (_) => _VisitEditor(
        retailers: _retailers,
        initialDate: _selectedDate,
        visit: visit,
      ),
    );
    if (saved == null) {
      return;
    }
    final visits = List<PlannedVisit>.from(_visits);
    final index = visits.indexWhere((item) => item.id == saved.id);
    if (index >= 0) {
      visits[index] = saved;
    } else {
      visits.insert(0, saved);
    }
    await _save(visits);
  }

  Future<void> _setStatus(
    PlannedVisit visit,
    PlannedVisitStatus status,
  ) async {
    final updated = visit.copyWith(status: status);
    await _save(
      _visits.map((item) => item.id == visit.id ? updated : item).toList(),
    );
  }

  Future<void> _delete(PlannedVisit visit) async {
    await _save(_visits.where((item) => item.id != visit.id).toList());
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final visible = _visibleVisits;
    final completed = visible
        .where((visit) => visit.status == PlannedVisitStatus.completed)
        .length;
    final pending = visible
        .where((visit) => visit.status == PlannedVisitStatus.pending)
        .length;
    final areas = <String>{
      'All areas',
      ..._visits.map((visit) => visit.area),
    }.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Beat Planner',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Optimize route',
            onPressed: _visibleVisits.isEmpty
                ? null
                : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RouteOptimizerScreen(
                          visits: _visibleVisits,
                          retailers: _retailers,
                        ),
                      ),
                    ),
            icon: const Icon(Icons.auto_awesome_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: FilledButton.icon(
              onPressed: () => _openVisitEditor(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Schedule visit'),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 18,
                22,
                isWide ? 32 : 18,
                32,
              ),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(value: false, label: Text('Daily')),
                          ButtonSegment(value: true, label: Text('Weekly')),
                        ],
                        selected: {_weekly},
                        onSelectionChanged: (selection) =>
                            setState(() => _weekly = selection.first),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(_formatPeriod()),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _SummaryCard(
                      label: 'Scheduled',
                      value: '${visible.length}',
                      color: const Color(0xFF146EF5),
                      icon: Icons.route_rounded,
                    ),
                    _SummaryCard(
                      label: 'Completed',
                      value: '$completed',
                      color: const Color(0xFF12A594),
                      icon: Icons.check_circle_rounded,
                    ),
                    _SummaryCard(
                      label: 'Pending',
                      value: '$pending',
                      color: const Color(0xFFF59E0B),
                      icon: Icons.pending_actions_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(
                  initialValue: _areaFilter,
                  decoration: const InputDecoration(
                    labelText: 'Area',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  items: areas
                      .map(
                        (area) => DropdownMenuItem(
                          value: area,
                          child: Text(area),
                        ),
                      )
                      .toList(),
                  onChanged: (area) =>
                      setState(() => _areaFilter = area ?? 'All areas'),
                ),
                const SizedBox(height: 18),
                if (visible.isEmpty)
                  const _PlannerEmpty()
                else
                  for (final area in _groupByArea(visible).entries)
                    _AreaSection(
                      area: area.key,
                      visits: area.value,
                      onEdit: _openVisitEditor,
                      onDelete: _delete,
                      onStatusChanged: _setStatus,
                    ),
              ],
            ),
    );
  }

  Map<String, List<PlannedVisit>> _groupByArea(
    List<PlannedVisit> visits,
  ) {
    final grouped = <String, List<PlannedVisit>>{};
    for (final visit in visits) {
      grouped.putIfAbsent(visit.area, () => []).add(visit);
    }
    return grouped;
  }

  String _formatPeriod() {
    final start = '${_selectedDate.day}/${_selectedDate.month}';
    if (!_weekly) {
      return start;
    }
    final end = _periodEnd;
    return '$start - ${end.day}/${end.month}';
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AreaSection extends StatelessWidget {
  const _AreaSection({
    required this.area,
    required this.visits,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  final String area;
  final List<PlannedVisit> visits;
  final ValueChanged<PlannedVisit> onEdit;
  final ValueChanged<PlannedVisit> onDelete;
  final void Function(PlannedVisit, PlannedVisitStatus) onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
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
              const Icon(Icons.location_on_rounded, color: Color(0xFF146EF5)),
              const SizedBox(width: 8),
              Text(
                area,
                style: const TextStyle(
                  color: Color(0xFF102A43),
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                '${visits.length} visits',
                style: const TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final visit in visits)
            _VisitTile(
              visit: visit,
              onEdit: () => onEdit(visit),
              onDelete: () => onDelete(visit),
              onStatusChanged: (status) => onStatusChanged(visit, status),
            ),
        ],
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({
    required this.visit,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
  });

  final PlannedVisit visit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<PlannedVisitStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final completed = visit.status == PlannedVisitStatus.completed;
    final skipped = visit.status == PlannedVisitStatus.skipped;
    final statusColor = completed
        ? const Color(0xFF12A594)
        : skipped
            ? const Color(0xFF64748B)
            : const Color(0xFFF59E0B);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              completed
                  ? Icons.check_rounded
                  : skipped
                      ? Icons.close_rounded
                      : Icons.schedule_rounded,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.shopName,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${visit.retailerName} · ${visit.scheduledAt.hour.toString().padLeft(2, '0')}:${visit.scheduledAt.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<PlannedVisitStatus>(
            value: visit.status,
            underline: const SizedBox.shrink(),
            items: PlannedVisitStatus.values
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.name),
                  ),
                )
                .toList(),
            onChanged: (status) {
              if (status != null) {
                onStatusChanged(status);
              }
            },
          ),
          IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: Colors.red),
          ),
        ],
      ),
    );
  }
}

class _VisitEditor extends StatefulWidget {
  const _VisitEditor({
    required this.retailers,
    required this.initialDate,
    this.visit,
  });

  final List<Retailer> retailers;
  final DateTime initialDate;
  final PlannedVisit? visit;

  @override
  State<_VisitEditor> createState() => _VisitEditorState();
}

class _VisitEditorState extends State<_VisitEditor> {
  final _formKey = GlobalKey<FormState>();
  late Retailer? _retailer;
  late final TextEditingController _areaController;
  late DateTime _date;
  TimeOfDay _time = const TimeOfDay(hour: 10, minute: 0);
  PlannedVisitStatus _status = PlannedVisitStatus.pending;

  @override
  void initState() {
    super.initState();
    final matches = widget.retailers.where(
      (retailer) => retailer.id == widget.visit?.retailerId,
    );
    _retailer = matches.isEmpty ? null : matches.first;
    _areaController =
        TextEditingController(text: widget.visit?.area ?? '');
    _date = widget.visit?.scheduledAt ?? widget.initialDate;
    if (widget.visit != null) {
      _time = TimeOfDay.fromDateTime(widget.visit!.scheduledAt);
      _status = widget.visit!.status;
    }
  }

  @override
  void dispose() {
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _date = date);
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null) {
      setState(() => _time = time);
    }
  }

  void _submit() {
    if (_retailer == null ||
        !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final scheduledAt = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );
    Navigator.pop(
      context,
      PlannedVisit(
        id: widget.visit?.id ??
            'planned-${DateTime.now().microsecondsSinceEpoch}',
        retailerId: _retailer!.id,
        retailerName: _retailer!.retailerName,
        shopName: _retailer!.shopName,
        area: _areaController.text.trim(),
        scheduledAt: scheduledAt,
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.visit == null ? 'Schedule visit' : 'Update schedule'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Retailer>(
                  initialValue: _retailer,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Retailer',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                  items: widget.retailers
                      .map(
                        (retailer) => DropdownMenuItem(
                          value: retailer,
                          child: Text(retailer.shopName),
                        ),
                      )
                      .toList(),
                  onChanged: (retailer) =>
                      setState(() => _retailer = retailer),
                  validator: (value) =>
                      value == null ? 'Select a retailer' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _areaController,
                  decoration: const InputDecoration(
                    labelText: 'Area',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter an area'
                      : null,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text('${_date.day}/${_date.month}/${_date.year}'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickTime,
                        icon: const Icon(Icons.schedule_outlined),
                        label: Text(_time.format(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<PlannedVisitStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: PlannedVisitStatus.values
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status.name),
                        ),
                      )
                      .toList(),
                  onChanged: (status) =>
                      setState(() => _status = status ?? _status),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}

class _PlannerEmpty extends StatelessWidget {
  const _PlannerEmpty();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: const Column(
        children: [
          Icon(Icons.route_outlined, size: 42, color: Color(0xFF94A3B8)),
          SizedBox(height: 10),
          Text(
            'No visits scheduled',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Schedule a retailer visit to build this beat.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
