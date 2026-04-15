import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:healthcare_club/core/theme/app_colors.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  String _selectedType = 'All';
  final MapController _mapController = MapController();

  final List<String> _filterTypes = [
    'All', 'Hospital', 'Pharmacy', 'Lab', 'Clinic'
  ];

  // Demo nearby places — in a real app, use Nominatim free API or device GPS
  final List<_NearbyPlace> _places = [
    _NearbyPlace(
      name: 'Sarvodaya Hospital',
      address: 'Sector-8, YMCA Rd, Faridabad',
      type: 'Hospital',
      rating: 4.6,
      isOpen: true,
      lat: 28.4089,
      lng: 77.3178,
    ),
    _NearbyPlace(
      name: 'Apollo Pharmacy',
      address: 'Sector-12, Faridabad',
      type: 'Pharmacy',
      rating: 4.2,
      isOpen: true,
      lat: 28.4105,
      lng: 77.3210,
    ),
    _NearbyPlace(
      name: 'Dr. Lal PathLabs',
      address: 'NIT, Faridabad',
      type: 'Lab',
      rating: 4.4,
      isOpen: false,
      lat: 28.3996,
      lng: 77.3122,
    ),
    _NearbyPlace(
      name: 'Max Healthcare Clinic',
      address: 'Sector-16, Faridabad',
      type: 'Clinic',
      rating: 4.0,
      isOpen: true,
      lat: 28.4140,
      lng: 77.3250,
    ),
  ];

  List<_NearbyPlace> get _filtered => _selectedType == 'All'
      ? _places
      : _places.where((p) => p.type == _selectedType).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Nearby Healthcare'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: _filterTypes.map((type) {
                final selected = _selectedType == type;
                return GestureDetector(
                  onTap: () => setState(() => _selectedType = type),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Map (free OpenStreetMap, no API key needed)
          Container(
            height: 220,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: FlutterMap(
              mapController: _mapController,
              options: const MapOptions(
                initialCenter: LatLng(28.4089, 77.3178),
                initialZoom: 14,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.healthcareclub.app',
                ),
                MarkerLayer(
                  markers: _filtered
                      .map((p) => Marker(
                            point: LatLng(p.lat, p.lng),
                            width: 36,
                            height: 36,
                            child: _MapMarker(type: p.type),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List
          Expanded(
            child: _filtered.isEmpty
                ? const Center(
                    child: Text(
                      'No places found',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _NearbyCard(place: _filtered[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NearbyPlace {
  final String name;
  final String address;
  final String type;
  final double rating;
  final bool isOpen;
  final double lat;
  final double lng;

  const _NearbyPlace({
    required this.name,
    required this.address,
    required this.type,
    required this.rating,
    required this.isOpen,
    required this.lat,
    required this.lng,
  });
}

class _MapMarker extends StatelessWidget {
  final String type;
  const _MapMarker({required this.type});

  Color get _color {
    switch (type) {
      case 'Hospital':
        return AppColors.emergency;
      case 'Pharmacy':
        return AppColors.primary;
      case 'Lab':
        return AppColors.vitalsBloodSugar;
      default:
        return AppColors.info;
    }
  }

  IconData get _icon {
    switch (type) {
      case 'Hospital':
        return Icons.local_hospital_rounded;
      case 'Pharmacy':
        return Icons.local_pharmacy_rounded;
      case 'Lab':
        return Icons.biotech_rounded;
      default:
        return Icons.medical_services_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: _color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _color.withOpacity(0.4),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(_icon, color: Colors.white, size: 18),
    );
  }
}

class _NearbyCard extends StatelessWidget {
  final _NearbyPlace place;
  const _NearbyCard({required this.place});

  IconData get _typeIcon {
    switch (place.type) {
      case 'Hospital':
        return Icons.local_hospital_rounded;
      case 'Pharmacy':
        return Icons.local_pharmacy_rounded;
      case 'Lab':
        return Icons.biotech_rounded;
      default:
        return Icons.medical_services_rounded;
    }
  }

  Color get _typeColor {
    switch (place.type) {
      case 'Hospital':
        return AppColors.emergency;
      case 'Pharmacy':
        return AppColors.primary;
      case 'Lab':
        return AppColors.vitalsBloodSugar;
      default:
        return AppColors.info;
    }
  }

  Future<void> _openMaps() async {
    final uri = Uri.parse(
        'https://www.openstreetmap.org/?mlat=${place.lat}&mlon=${place.lng}&zoom=16');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _typeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_typeIcon, color: _typeColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  place.address,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: AppColors.star, size: 14),
                    const SizedBox(width: 2),
                    Text(
                      '${place.rating}',
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: place.isOpen
                            ? AppColors.surfaceVariant
                            : AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        place.isOpen ? 'Open' : 'Closed',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: place.isOpen
                              ? AppColors.primary
                              : AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _openMaps,
            icon: const Icon(Icons.directions_rounded,
                color: AppColors.primary, size: 24),
          ),
        ],
      ),
    );
  }
}
