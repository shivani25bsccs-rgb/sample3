import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/beat_plan_store.dart';

class VisitCalendarScreen extends StatefulWidget {
  const VisitCalendarScreen({super.key});

  @override
  State<VisitCalendarScreen> createState() => _VisitCalendarScreenState();
}

class _VisitCalendarScreenState extends State<VisitCalendarScreen> {
  final _store = BeatPlanStore();
  List<PlannedVisit> _visits = [];
  bool _loading = true;
  bool _weekly = false;
  DateTime _selectedDate = DateTime.now();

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

  Future<void> _save(List<PlannedVisit> visits) async {
    setState(() => _visits = visits);
    await _store.save(visits);
  }

  DateTime get _periodEnd =>
      _weekly ? _selectedDate.add(const Duration(days: 6)) : _selectedDate;

  List<PlannedVisit> get _periodVisits {
    final start = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    final end = DateTime(
      _periodEnd.year,
      _periodEnd.month,
      _periodEnd.day,
    ).add(const Duration(days: 1));
    return _visits
        .where((visit) =>
            !visit.scheduledAt.isBefore(start) &&
            visit.scheduledAt.isBefore(end))
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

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

  Future<void> _reschedule(PlannedVisit visit) async {
    final date = await showDatePicker(
      context: context,
      initialDate: visit.scheduledAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(visit.scheduledAt),
    );
    if (time == null) {
      return;
    }
    final updated = visit.copyWith(
      scheduledAt: DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
    await _save(
      _visits.map((item) => item.id == visit.id ? updated : item).toList(),
    );
  }

  Future<void> _editReminder(PlannedVisit visit) async {
    final options = <int>[0, 15, 30, 60, 120];
    final reminder = await showDialog<int>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Reminder'),
        children: options
            .map(
              (minutes) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, minutes),
                child: Text(
                  minutes == 0
                      ? 'No reminder'
                      : '$minutes minutes before',
                ),
              ),
            )
            .toList(),
      ),
    );
    if (reminder == null) {
      return;
    }
    await _save(
      _visits
          .map(
            (item) => item.id == visit.id
                ? item.copyWith(reminderMinutes: reminder)
                : item,
          )
          .toList(),
    );
  }

  Future<void> _setStatus(
    PlannedVisit visit,
    PlannedVisitStatus status,
  ) async {
    await _save(
      _visits
          .map(
            (item) => item.id == visit.id ? item.copyWith(status: status) : item,
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final periodVisits = _periodVisits;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Visit Calendar',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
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
                _CalendarHeader(
                  weekly: _weekly,
                  label: _periodLabel(),
                  onPickDate: _pickDate,
                  onViewChanged: (weekly) =>
                      setState(() => _weekly = weekly),
                ),
                const SizedBox(height: 18),
                if (_weekly)
                  _WeekStrip(
                    selectedDate: _selectedDate,
                    onDateSelected: (date) =>
                        setState(() => _selectedDate = date),
                    dates: List.generate(
                      7,
                      (index) => _selectedDate.add(Duration(days: index)),
                    ),
                  ),
                const SizedBox(height: 18),
                if (periodVisits.isEmpty)
                  const _CalendarEmpty()
                else
                  for (final visit in periodVisits)
                    _CalendarAppointment(
                      visit: visit,
                      onReschedule: () => _reschedule(visit),
                      onReminder: () => _editReminder(visit),
                      onStatusChanged: (status) =>
                          _setStatus(visit, status),
                    ),
              ],
            ),
    );
  }

  String _periodLabel() {
    final start =
        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
    if (!_weekly) {
      return start;
    }
    final end = _periodEnd;
    return '$start - ${end.day}/${end.month}/${end.year}';
  }
}

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.weekly,
    required this.label,
    required this.onPickDate,
    required this.onViewChanged,
  });

  final bool weekly;
  final String label;
  final VoidCallback onPickDate;
  final ValueChanged<bool> onViewChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Daily')),
              ButtonSegment(value: true, label: Text('Weekly')),
            ],
            selected: {weekly},
            onSelectionChanged: (selection) =>
                onViewChanged(selection.first),
          ),
        ),
        const SizedBox(width: 12),
        OutlinedButton.icon(
          onPressed: onPickDate,
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(label),
        ),
      ],
    );
  }
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selectedDate,
    required this.onDateSelected,
    required this.dates,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final List<DateTime> dates;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: dates
            .map(
              (date) => Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => onDateSelected(date),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: 76,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: date.day == selectedDate.day &&
                              date.month == selectedDate.month &&
                              date.year == selectedDate.year
                          ? const Color(0xFF146EF5)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5EAF1)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _weekday(date),
                          style: TextStyle(
                            color: date.day == selectedDate.day &&
                                    date.month == selectedDate.month &&
                                    date.year == selectedDate.year
                                ? Colors.white70
                                : const Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day}',
                          style: TextStyle(
                            color: date.day == selectedDate.day &&
                                    date.month == selectedDate.month &&
                                    date.year == selectedDate.year
                                ? Colors.white
                                : const Color(0xFF102A43),
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
  }

  String _weekday(DateTime date) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][date.weekday - 1];
}

class _CalendarAppointment extends StatelessWidget {
  const _CalendarAppointment({
    required this.visit,
    required this.onReschedule,
    required this.onReminder,
    required this.onStatusChanged,
  });

  final PlannedVisit visit;
  final VoidCallback onReschedule;
  final VoidCallback onReminder;
  final ValueChanged<PlannedVisitStatus> onStatusChanged;

  @override
  Widget build(BuildContext context) {
    final color = visit.status == PlannedVisitStatus.completed
        ? const Color(0xFF12A594)
        : visit.status == PlannedVisitStatus.skipped
            ? const Color(0xFF64748B)
            : const Color(0xFFF59E0B);
    final time = TimeOfDay.fromDateTime(visit.scheduledAt).format(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          Container(
            width: 74,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              time,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  visit.shopName,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${visit.retailerName} · ${visit.area}',
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  visit.reminderMinutes == 0
                      ? 'No reminder'
                      : 'Reminder ${visit.reminderMinutes} min before',
                  style: const TextStyle(
                    color: Color(0xFF146EF5),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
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
          IconButton(
            tooltip: 'Edit reminder',
            onPressed: onReminder,
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Reschedule',
            onPressed: onReschedule,
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
    );
  }
}

class _CalendarEmpty extends StatelessWidget {
  const _CalendarEmpty();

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
          Icon(
            Icons.event_available_outlined,
            size: 42,
            color: Color(0xFF94A3B8),
          ),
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
            'Schedule a retailer visit to see it here.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
