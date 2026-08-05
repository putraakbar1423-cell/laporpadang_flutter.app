import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:laporpadang1/core/theme/app_colors.dart';

/// Simple location picker backed by Google Maps.
/// Returns the chosen [LatLng] + address string when the user confirms.
class LocationPickerScreen extends StatefulWidget {
  final LatLng? initial;
  final String? initialAddress;
  const LocationPickerScreen({super.key, this.initial, this.initialAddress});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late LatLng _picked;
  final Set<Marker> _markers = {};

  // Center of Padang as a sensible default.
  static const LatLng _padang = LatLng(-0.9471, 100.4172);

  @override
  void initState() {
    super.initState();
    _picked = widget.initial ?? _padang;
    _updateMarker();
  }

  void _updateMarker() {
    _markers.clear();
    _markers.add(
      Marker(
        markerId: const MarkerId('pick'),
        position: _picked,
        infoWindow: const InfoWindow(title: 'Lokasi Laporan'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi'),
        backgroundColor: AppColors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _picked),
            child: const Text('Pilih', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _picked, zoom: 15),
            markers: _markers,
            onTap: (pos) => setState(() {
              _picked = pos;
              _updateMarker();
            }),
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
          ),
          Positioned(
            bottom: 24,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: AppColors.black.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.primaryGreen),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Koordinat', style: TextStyle(fontSize: 12, color: AppColors.gray)),
                        Text('${_picked.latitude.toStringAsFixed(5)}, ${_picked.longitude.toStringAsFixed(5)}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, _picked),
                    style: ElevatedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: const Text('Gunakan'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
