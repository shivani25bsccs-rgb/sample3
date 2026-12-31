import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';
import '../services/route_optimizer.dart';

class RouteOptimizerScreen extends StatefulWidget {
  const RouteOptimizerScreen({
    super.key,
    required this.visits,
    required this.retailers,
  });

  final List<PlannedVisit> visits;
  final List<Retailer> retailers;

  @override
  State<RouteOptimizerScreen> createState() => _RouteOptimizerScreenState();
}

class _RouteOptimizerScreenState extends State<RouteOptimizerScreen> {
  late List<PlannedVisit> _ordered;
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    final retailerMap = {
      for (final retailer in widget.retailers) retailer.id: retailer,
    };
    _ordered = const RouteOptimizer()
        .optimize(visits: widget.visits, retailers: retailerMap)
        .visits;
  }

  OptimizedRoute get _route {
    final retailerMap = {
      for (final retailer in widget.retailers) retailer.id: retailer,
    };
    return const RouteOptimizer().optimize(
      visits: _ordered,
      retailers: retailerMap,
      preserveOrder: true,
    );
  }

  List<LatLng> get _points => _ordered
      .map((visit) => widget.retailers
          .where((retailer) => retailer.id == visit.retailerId)
          .where((retailer) =>
              retailer.latitude != null && retailer.longitude != null)
          .map((retailer) => LatLng(retailer.latitude!, retailer.longitude!)))
      .expand((points) => points)
      .toList();

  Future<void> _openNavigation() async {
    final points = _points;
    if (points.isEmpty) {
      return;
    }
    final destination = points.last;
    final waypoints = points
        .take(points.length - 1)
        .map((point) => '${point.latitude},${point.longitude}')
        .join('|');
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${destination.latitude},${destination.longitude}'
      '${waypoints.isEmpty ? '' : '&waypoints=$waypoints'}'
      '&travelmode=driving',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex--;
      }
      final visit = _ordered.removeAt(oldIndex);
      _ordered.insert(newIndex, visit);
    });
  }

  @override
  Widget build(BuildContext context) {
    final route = _route;
    final locatedPoints = _points;
    final center = locatedPoints.isEmpty
        ? const LatLng(28.6139, 77.2090)
        : locatedPoints.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Route optimization'),
        actions: [
          IconButton(
            tooltip: 'Open driving directions',
            onPressed: _openNavigation,
            icon: const Icon(Icons.directions_rounded),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          final map = FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: center, initialZoom: 13),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.rainwater_calculator',
              ),
              PolylineLayer(
                polylines: [
                  if (locatedPoints.length > 1)
                    Polyline(
                      points: locatedPoints,
                      color: const Color(0xFF146EF5),
                      strokeWidth: 5,
                    ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (var i = 0; i < locatedPoints.length; i++)
                    Marker(
                      point: locatedPoints[i],
                      width: 42,
                      height: 42,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFF146EF5),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
          final summary = Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE5EAF1)),
            ),
            child: Row(
              children: [
                _RouteStat(
                  icon: Icons.social_distance_rounded,
                  label: 'Est. distance',
                  value: _formatDistance(route.distanceMeters),
                ),
                const SizedBox(width: 24),
                _RouteStat(
                  icon: Icons.schedule_rounded,
                  label: 'Est. travel',
                  value: '${route.travelMinutes} min',
                ),
              ],
            ),
          );
          final sequence = Expanded(
            child: Container(
              color: const Color(0xFFF4F7FB),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 18, 18, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Visit sequence',
                            style: TextStyle(
                              color: Color(0xFF102A43),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Icon(Icons.drag_handle_rounded),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ReorderableListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                      itemCount: _ordered.length,
                      onReorder: _onReorder,
                      itemBuilder: (context, index) {
                        final visit = _ordered[index];
                        return Container(
                          key: ValueKey(visit.id),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: const Color(0xFFE5EAF1),
                            ),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 17,
                                backgroundColor: const Color(0xFFE5F0FF),
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    color: Color(0xFF146EF5),
                                    fontWeight: FontWeight.w800,
                                  ),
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
                                    Text(
                                      visit.area,
                                      style: const TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.drag_handle_rounded,
                                color: Color(0xFF94A3B8),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(flex: 3, child: map),
                SizedBox(
                  width: 390,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: summary,
                      ),
                      sequence,
                    ],
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              Expanded(flex: 3, child: map),
              Padding(
                padding: const EdgeInsets.all(12),
                child: summary,
              ),
              Expanded(flex: 2, child: sequence),
            ],
          );
        },
      ),
    );
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}

class _RouteStat extends StatelessWidget {
  const _RouteStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF146EF5)),
          const SizedBox(width: 8),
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
                Text(
                  value,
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
}
