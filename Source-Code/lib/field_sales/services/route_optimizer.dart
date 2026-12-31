import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/models.dart';

class RouteSegment {
  const RouteSegment({
    required this.from,
    required this.to,
    required this.distanceMeters,
  });

  final PlannedVisit from;
  final PlannedVisit to;
  final double distanceMeters;
}

class OptimizedRoute {
  const OptimizedRoute({
    required this.visits,
    required this.segments,
  });

  final List<PlannedVisit> visits;
  final List<RouteSegment> segments;

  double get distanceMeters =>
      segments.fold(0, (total, segment) => total + segment.distanceMeters);

  int get travelMinutes => (distanceMeters / 500).ceil();
}

class RouteOptimizer {
  const RouteOptimizer();

  OptimizedRoute optimize({
    required List<PlannedVisit> visits,
    required Map<String, Retailer> retailers,
    bool preserveOrder = false,
  }) {
    if (preserveOrder) {
      final segments = <RouteSegment>[];
      for (var i = 0; i < visits.length - 1; i++) {
        final fromLocation = _locationFor(visits[i], retailers);
        final toLocation = _locationFor(visits[i + 1], retailers);
        if (fromLocation != null && toLocation != null) {
          segments.add(
            RouteSegment(
              from: visits[i],
              to: visits[i + 1],
              distanceMeters: Geolocator.distanceBetween(
                fromLocation.latitude,
                fromLocation.longitude,
                toLocation.latitude,
                toLocation.longitude,
              ),
            ),
          );
        }
      }
      return OptimizedRoute(visits: visits, segments: segments);
    }
    final remaining = <PlannedVisit>[
      ...visits.where((visit) => _locationFor(visit, retailers) != null),
    ];
    final located = <PlannedVisit>[
      ...visits.where((visit) => _locationFor(visit, retailers) == null),
    ];
    final ordered = <PlannedVisit>[];
    LatLng? current;

    while (remaining.isNotEmpty) {
      remaining.sort((a, b) {
        final aLocation = _locationFor(a, retailers)!;
        final bLocation = _locationFor(b, retailers)!;
        final aDistance = current == null
            ? 0.0
            : Geolocator.distanceBetween(
                current!.latitude,
                current!.longitude,
                aLocation.latitude,
                aLocation.longitude,
              );
        final bDistance = current == null
            ? 0.0
            : Geolocator.distanceBetween(
                current!.latitude,
                current!.longitude,
                bLocation.latitude,
                bLocation.longitude,
              );
        final areaComparison = current == null
            ? a.area.compareTo(b.area)
            : 0;
        return areaComparison != 0
            ? areaComparison
            : aDistance.compareTo(bDistance);
      });
      final next = remaining.removeAt(0);
      ordered.add(next);
      current = _locationFor(next, retailers);
    }
    ordered.addAll(located);

    final segments = <RouteSegment>[];
    for (var i = 0; i < ordered.length - 1; i++) {
      final from = ordered[i];
      final to = ordered[i + 1];
      final fromLocation = _locationFor(from, retailers);
      final toLocation = _locationFor(to, retailers);
      if (fromLocation != null && toLocation != null) {
        segments.add(
          RouteSegment(
            from: from,
            to: to,
            distanceMeters: Geolocator.distanceBetween(
              fromLocation.latitude,
              fromLocation.longitude,
              toLocation.latitude,
              toLocation.longitude,
            ),
          ),
        );
      }
    }
    return OptimizedRoute(visits: ordered, segments: segments);
  }

  LatLng? _locationFor(PlannedVisit visit, Map<String, Retailer> retailers) {
    final retailer = retailers[visit.retailerId];
    if (retailer?.latitude == null || retailer?.longitude == null) {
      return null;
    }
    return LatLng(retailer!.latitude!, retailer.longitude!);
  }
}
