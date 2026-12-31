import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/retailer_store.dart';
import '../services/visit_store.dart';
import 'retailer_map_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _store = RetailerStore();
  List<Retailer> _retailers = [];
  bool _loading = true;
  String _query = '';
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final retailers = await _store.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _retailers = retailers;
      _loading = false;
    });
  }

  List<Retailer> get _filtered {
    final query = _query.toLowerCase().trim();
    return _retailers.where((retailer) {
      final matchesQuery = query.isEmpty ||
          retailer.retailerName.toLowerCase().contains(query) ||
          retailer.shopName.toLowerCase().contains(query) ||
          retailer.contactNumber.contains(query) ||
          retailer.address.toLowerCase().contains(query);
      final matchesCategory =
          _category == 'All' || retailer.category == _category;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  Future<void> _save(List<Retailer> retailers) async {
    setState(() => _retailers = retailers);
    await _store.save(retailers);
  }

  Future<void> _openEditor([Retailer? retailer]) async {
    final saved = await showDialog<Retailer>(
      context: context,
      builder: (_) => _RetailerEditor(retailer: retailer),
    );
    if (saved == null) {
      return;
    }
    final retailers = List<Retailer>.from(_retailers);
    final index = retailers.indexWhere((item) => item.id == saved.id);
    if (index >= 0) {
      retailers[index] = saved;
    } else {
      retailers.insert(0, saved);
    }
    await _save(retailers);
  }

  Future<void> _delete(Retailer retailer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete retailer?'),
        content: Text(
          '${retailer.shopName} will be removed from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await _save(
      _retailers.where((item) => item.id != retailer.id).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final categories = <String>{
      'All',
      ..._retailers.map((retailer) => retailer.category),
    }.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text(
          'Retailers',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: FilledButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Add retailer'),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(
                isWide ? 32 : 18,
                24,
                isWide ? 32 : 18,
                32,
              ),
              children: [
                const Text(
                  'Retailer directory',
                  style: TextStyle(
                    color: Color(0xFF102A43),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Manage retailer profiles and purchase history.',
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 18),
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search name, shop, phone or address',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFFE5EAF1)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: categories
                        .map(
                          (category) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(category),
                              selected: _category == category,
                              onSelected: (_) =>
                                  setState(() => _category = category),
                              selectedColor: const Color(0xFFE5F0FF),
                              labelStyle: TextStyle(
                                color: _category == category
                                    ? const Color(0xFF146EF5)
                                    : const Color(0xFF64748B),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: 18),
                if (_filtered.isEmpty)
                  const _EmptyState()
                else
                  for (final retailer in _filtered)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _RetailerCard(
                        retailer: retailer,
                        onOpen: () => _openProfile(retailer),
                        onMap: () => _openMap(retailer),
                        onEdit: () => _openEditor(retailer),
                        onDelete: () => _delete(retailer),
                      ),
                    ),
              ],
            ),
    );
  }

  void _openProfile(Retailer retailer) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _RetailerProfileScreen(retailer: retailer),
      ),
    );
  }

  void _openMap(Retailer retailer) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RetailerMapScreen(
          retailer: retailer,
          retailers: _retailers,
        ),
      ),
    );
  }
}

class _RetailerCard extends StatelessWidget {
  const _RetailerCard({
    required this.retailer,
    required this.onOpen,
    required this.onMap,
    required this.onEdit,
    required this.onDelete,
  });

  final Retailer retailer;
  final VoidCallback onOpen;
  final VoidCallback onMap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE5F0FF),
            child: Text(
              retailer.shopName.substring(
                0,
                retailer.shopName.length < 2 ? retailer.shopName.length : 2,
              ).toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF146EF5),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: InkWell(
              onTap: onOpen,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    retailer.shopName,
                    style: const TextStyle(
                      color: Color(0xFF102A43),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${retailer.retailerName} · ${retailer.category}',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    retailer.contactNumber,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Edit retailer',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete retailer',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
          ),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
          IconButton(
            tooltip: 'View on map',
            onPressed: onMap,
            icon: const Icon(
              Icons.map_outlined,
              color: Color(0xFF146EF5),
            ),
          ),
        ],
      ),
    );
  }
}

class _RetailerEditor extends StatefulWidget {
  const _RetailerEditor({this.retailer});

  final Retailer? retailer;

  @override
  State<_RetailerEditor> createState() => _RetailerEditorState();
}

class _RetailerEditorState extends State<_RetailerEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _retailerName;
  late final TextEditingController _shopName;
  late final TextEditingController _contactNumber;
  late final TextEditingController _address;
  late final TextEditingController _category;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;

  @override
  void initState() {
    super.initState();
    _retailerName =
        TextEditingController(text: widget.retailer?.retailerName);
    _shopName = TextEditingController(text: widget.retailer?.shopName);
    _contactNumber =
        TextEditingController(text: widget.retailer?.contactNumber);
    _address = TextEditingController(text: widget.retailer?.address);
    _category = TextEditingController(text: widget.retailer?.category);
    _latitude = TextEditingController(
      text: widget.retailer?.latitude?.toString(),
    );
    _longitude = TextEditingController(
      text: widget.retailer?.longitude?.toString(),
    );
  }

  @override
  void dispose() {
    _retailerName.dispose();
    _shopName.dispose();
    _contactNumber.dispose();
    _address.dispose();
    _category.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    Navigator.pop(
      context,
      Retailer(
        id: widget.retailer?.id ??
            'retailer-${DateTime.now().microsecondsSinceEpoch}',
        retailerName: _retailerName.text.trim(),
        shopName: _shopName.text.trim(),
        contactNumber: _contactNumber.text.trim(),
        address: _address.text.trim(),
        category: _category.text.trim(),
        latitude: double.tryParse(_latitude.text.trim()),
        longitude: double.tryParse(_longitude.text.trim()),
        purchaseHistory: widget.retailer?.purchaseHistory ?? const [],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.retailer == null ? 'Add retailer' : 'Edit retailer'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _EditorField(
                  controller: _retailerName,
                  label: 'Retailer name',
                  icon: Icons.person_outline,
                ),
                _EditorField(
                  controller: _shopName,
                  label: 'Shop name',
                  icon: Icons.storefront_outlined,
                ),
                _EditorField(
                  controller: _contactNumber,
                  label: 'Contact number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) => value == null || value.trim().length < 7
                      ? 'Enter a valid contact number'
                      : null,
                ),
                _EditorField(
                  controller: _address,
                  label: 'Address',
                  icon: Icons.location_on_outlined,
                  maxLines: 2,
                ),
                _EditorField(
                  controller: _category,
                  label: 'Category',
                  icon: Icons.category_outlined,
                ),
                Row(
                  children: [
                    Expanded(
                      child: _EditorField(
                        controller: _latitude,
                        label: 'Latitude',
                        icon: Icons.south_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EditorField(
                        controller: _longitude,
                        label: 'Longitude',
                        icon: Icons.east_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                      ),
                    ),
                  ],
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

class _EditorField extends StatelessWidget {
  const _EditorField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator ??
            (value) =>
                value == null || value.trim().isEmpty ? '$label is required' : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _RetailerProfileScreen extends StatelessWidget {
  const _RetailerProfileScreen({required this.retailer});

  final Retailer retailer;

  @override
  Widget build(BuildContext context) {
    final purchases = [...retailer.purchaseHistory]
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(title: Text(retailer.shopName)),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF146EF5), Color(0xFF084CB4)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  retailer.shopName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${retailer.retailerName} · ${retailer.category}',
                  style: const TextStyle(color: Color(0xFFDCEAFF)),
                ),
                const SizedBox(height: 18),
                Text(
                  'Lifetime value: ₹${retailer.lifetimeValue.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ProfileDetail(
            icon: Icons.phone_outlined,
            label: 'Contact',
            value: retailer.contactNumber,
          ),
          _ProfileDetail(
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: retailer.address,
          ),
          const SizedBox(height: 8),
          const Text(
            'Purchase history',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<Visit>>(
            future: VisitStore().load(),
            builder: (context, snapshot) {
              final history = (snapshot.data ?? [])
                  .where(
                    (visit) =>
                        visit.customerId == retailer.id &&
                        visit.status == VisitStatus.completed,
                  )
                  .toList()
                ..sort(
                  (a, b) => (b.completedAt ?? b.plannedAt)
                      .compareTo(a.completedAt ?? a.plannedAt),
                );
              if (history.isEmpty) {
                return const Text('No completed visits recorded.');
              }
              return Column(
                children: history
                    .map(
                      (visit) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5EAF1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_formatVisitDate(visit.completedAt ?? visit.plannedAt)} · ${_formatDuration(visit.duration)}',
                              style: const TextStyle(
                                color: Color(0xFF102A43),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (visit.note?.isNotEmpty == true) ...[
                              const SizedBox(height: 5),
                              Text(
                                visit.note!,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          if (purchases.isEmpty)
            const Text('No purchases recorded.')
          else
            for (final purchase in purchases)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5EAF1)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_rounded,
                      color: Color(0xFF146EF5),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${purchase.date.day}/${purchase.date.month}/${purchase.date.year} · ${purchase.items} items',
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '₹${purchase.amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        color: Color(0xFF102A43),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  String _formatVisitDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    if (minutes < 60) {
      return '$minutes min';
    }
    return '${duration.inHours}h ${minutes.remainder(60)}m';
  }
}

class _ProfileDetail extends StatelessWidget {
  const _ProfileDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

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
          Icon(icon, color: const Color(0xFF146EF5)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF102A43),
                    fontWeight: FontWeight.w700,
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5EAF1)),
      ),
      child: const Column(
        children: [
          Icon(Icons.storefront_outlined, size: 42, color: Color(0xFF94A3B8)),
          SizedBox(height: 10),
          Text(
            'No retailers found',
            style: TextStyle(
              color: Color(0xFF102A43),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try another search or category.',
            style: TextStyle(color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}
