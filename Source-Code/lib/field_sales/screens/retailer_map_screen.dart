import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/models.dart';

class RetailerMapScreen extends StatefulWidget {
  const RetailerMapScreen({
    super.key,
    required this.retailer,
    required this.retailers,
  });

  final Retailer retailer;
  final List<Retailer> retailers;

  @override
  State<RetailerMapScreen> createState() => _RetailerMapScreenState();
}

class _RetailerMapScreenState extends State<RetailerMapScreen> {
  final _mapController = MapController();
  Position? _executivePosition;
  String? _locationError;
  bool _requestingLocation = false;

  @override
  void initState() {
    super.initState();
    _requestCurrentLocation();
  }

  Future<void> _requestCurrentLocation() async {
    setState(() {
      _requestingLocation = true;
      _locationError = null;
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw const LocationException(
          'Location services are turned off.',
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const LocationException(
          'Location permission is required to show your position.',
        );
      }
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) {
        return;
      }
      setState(() => _executivePosition = position);
      final destination = _destination;
      _mapController.move(
        LatLng(
          (position.latitude + destination.latitude) / 2,
          (position.longitude + destination.longitude) / 2,
        ),
        13,
      );
    } on LocationException catch (error) {
      if (mounted) {
        setState(() => _locationError = error.message);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _locationError =
              'Unable to obtain your current location.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _requestingLocation = false);
      }
    }
  }

  LatLng get _destination => LatLng(
        widget.retailer.latitude ?? 28.6139,
        widget.retailer.longitude ?? 77.2090,
      );

  Future<void> _openDirections() async {
    final destination = _destination;
    final origin = _executivePosition;
    final uri = Uri.parse(
      origin == null
          ? 'https://www.google.com/maps/search/?api=1&query=${destination.latitude},${destination.longitude}'
          : 'https://www.google.com/maps/dir/?api=1&origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&travelmode=driving',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open navigation.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final retailers = widget.retailers.where((retailer) {
      if (retailer.latitude == null || retailer.longitude == null) {
        return false;
      }
      if (_executivePosition == null) {
        return true;
      }
      final meters = Geolocator.distanceBetween(
        _executivePosition!.latitude,
        _executivePosition!.longitude,
        retailer.latitude!,
        retailer.longitude!,
      );
      return meters <= 5000;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.retailer.shopName),
        actions: [
          IconButton(
            tooltip: 'Refresh location',
            onPressed: _requestingLocation ? null : _requestCurrentLocation,
            icon: const Icon(Icons.my_location_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _destination,
              initialZoom: 13,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.rainwater_calculator',
              ),
              MarkerLayer(
                markers: [
                  ...retailers.map(
                    (retailer) => Marker(
                      point: LatLng(
                        retailer.latitude!,
                        retailer.longitude!,
                      ),
                      width: 42,
                      height: 42,
                      child: Tooltip(
                        message:
                            '${retailer.shopName}\n${retailer.address}',
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: Color(0xFF146EF5),
                          size: 34,
                        ),
                      ),
                    ),
                  ),
                  if (_executivePosition != null)
                    Marker(
                      point: LatLng(
                        _executivePosition!.latitude,
                        _executivePosition!.longitude,
                      ),
                      width: 44,
                      height: 44,
                      child: const Icon(
                        Icons.navigation_rounded,
                        color: Color(0xFF12A594),
                        size: 38,
                      ),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Color(0x22000000), blurRadius: 18),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFF146EF5),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.retailer.shopName,
                          style: const TextStyle(
                            color: Color(0xFF102A43),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.retailer.address,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                        ),
                        if (_executivePosition != null)
                          Text(
                            '${_distanceLabel(_executivePosition!, _destination)} away',
                            style: const TextStyle(
                              color: Color(0xFF146EF5),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: FilledButton.icon(
              onPressed: _openDirections,
              icon: const Icon(Icons.directions_rounded),
              label: const Text('Get directions'),
            ),
          ),
          if (_requestingLocation)
            const Positioned(
              right: 22,
              top: 112,
              child: CircularProgressIndicator(),
            ),
          if (_locationError != null)
            Positioned(
              left: 16,
              right: 16,
              top: 112,
              child: Material(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _locationError!,
                    style: const TextStyle(
                      color: Color(0xFF9A5700),
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _distanceLabel(Position origin, LatLng destination) {
    final meters = Geolocator.distanceBetween(
      origin.latitude,
      origin.longitude,
      destination.latitude,
      destination.longitude,
    );
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }
}

class LocationException implements Exception {
  const LocationException(this.message);

  final String message;
}
